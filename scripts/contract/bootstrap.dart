import 'dart:convert';
import 'dart:io';

import '../support.dart';

Future<void> main(List<String> args) async {
  final context = ToolContext.fromScript(Platform.script);

  try {
    final parsed = _parseArgs(args);
    if (parsed.showHelp) {
      stdout.writeln(_usage);
      return;
    }

    await bootstrapGeneratedSources(
      context,
      openApiPath: parsed.openApiPath,
      skipClient: parsed.skipClient,
      skipPubGet: parsed.skipPubGet,
      skipAppCodegen: parsed.skipAppCodegen,
    );
  } on ProcessException catch (error) {
    stderr.writeln(error.message);
    exitCode = error.errorCode;
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    stderr.writeln('');
    stderr.writeln(_usage);
    exitCode = 64;
  } on StateError catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}

Future<void> bootstrapGeneratedSources(
  ToolContext context, {
  String? openApiPath,
  bool skipClient = false,
  bool skipPubGet = false,
  bool skipAppCodegen = false,
}) async {
  // Must precede `flutter pub get`: that command runs Flutter's synthetic
  // localizations package step, which needs `lib/l10n/app_{zh,en}.arb`. Those
  // are merge products and gitignored, so a fresh clone has only
  // `lib/l10n/src/` and pub get fails on the missing `template-arb-file`. The
  // merge is idempotent, so running it unconditionally is safe.
  await runLoggedCommand(
    'dart',
    ['scripts/l10n/arb_tools.dart', 'merge'],
    workingDirectory: context.repoRoot,
    stepName: 'dart scripts/l10n/arb_tools.dart merge',
  );
  stdout.writeln('');

  if (!skipPubGet) {
    await runLoggedCommand(
      'flutter',
      ['pub', 'get'],
      workingDirectory: context.repoRoot,
      stepName: 'flutter pub get',
    );
    stdout.writeln('');
  }

  // Build the client branch and app codegen branch in parallel — they
  // have no dependency on each other after root pub get completes.
  final futures = <Future<void>>[];

  if (!skipClient) {
    futures.add(_buildClient(context, openApiPath: openApiPath));
    futures.add(_buildGraphqlTypes(context));
  }

  if (!skipAppCodegen) {
    futures.add(_buildAppCodegen(context));
  }

  if (futures.isNotEmpty) {
    await Future.wait(futures);
  }
}

Future<void> _buildGraphqlTypes(ToolContext context) async {
  await runLoggedCommand(
    'dart',
    ['run', 'scripts/contract/generate_graphql.dart'],
    workingDirectory: context.repoRoot,
    stepName: 'dart run scripts/contract/generate_graphql.dart',
  );
  stdout.writeln('');
}

Future<void> _buildClient(ToolContext context, {String? openApiPath}) async {
  final openApiFile = resolveRequiredOpenApiFile(
    openApiPath,
    defaultLucentRoot: context.lucentRoot,
    repoRoot: context.repoRoot,
  );
  verifyOpenApiJson(openApiFile);

  // openapi-generator 7.x 的 dart-dio 模板无法为「原始类型 anyOf（如
  // boolean|string）」生成合法字段，会产出空类与悬空 override，随后
  // build_runner 解析失败。仅对这类原始类型联合做生成前视图归一化（去掉
  // 联合保留无类型 schema，dart 侧映射为 Object?），不修改合同原件，也不
  // 影响对象引用型 oneOf/anyOf。
  final sanitizedOpenApiDir = await Directory.systemTemp.createTemp(
    'luminous-openapi-input-',
  );
  final sanitizedOpenApiFile = _sanitizePrimitiveUnions(
    openApiFile,
    sanitizedOpenApiDir,
  );

  final generatedClientRoot = Directory(
    '${context.repoRoot.path}${Platform.pathSeparator}generated'
    '${Platform.pathSeparator}lucent_api',
  );
  if (!generatedClientRoot.existsSync()) {
    throw StateError(
      'Generated client directory not found: ${generatedClientRoot.path}',
    );
  }

  final generatorConfig = File(
    '${context.repoRoot.path}${Platform.pathSeparator}openapi_gen_config.json',
  );
  if (!generatorConfig.existsSync()) {
    throw StateError(
      'OpenAPI generator config not found: ${generatorConfig.path}',
    );
  }

  // 生成前清空 tracked client 的 lib 旧产物:openapi 再生成只做合并拷贝,若合同
  // 侧删除/重命名了 schema 或 endpoint,旧版生成的 api/model/supporting 文件会
  // 残留(如按参数/属性命名的空 model),随后 build_runner 在畸形文件上解析失败。
  // lib 下全部是生成物(lucent_api.dart、src/api、src/model、src/auth 及由
  // build_runner 落盘的 *.g.dart),整树删除后由下面的拷贝步骤重建精确镜像。
  final generatedLib = Directory(
    '${generatedClientRoot.path}${Platform.pathSeparator}lib',
  );
  if (generatedLib.existsSync()) {
    await generatedLib.delete(recursive: true);
  }

  final filteredOutputs = <Directory>[];
  final supportingOutput = await Directory.systemTemp.createTemp(
    'luminous-openapi-supporting-',
  );
  final fullOutput = await Directory.systemTemp.createTemp(
    'luminous-openapi-full-',
  );

  try {
    // 阶段 1（全量）:一次生成全部 apis/models/supporting 到临时目录，把
    // 完整 lib 树（含 _filteredClients 未覆盖的客户端，如
    // MedicineRemindersApi）归一化拷贝进 generated/lucent_api。
    // 与过滤再生相同：关闭 docs/tests 生成（模型测试模板使用 null-aware
    // 元素语法，会重写跟踪中的既有测试并破坏构建），且 pubspec.yaml 等
    // 模板文件不拷贝（保留仓库跟踪的 SDK 约束）。
    await _generateFullApiClient(
      context,
      openApiFile: sanitizedOpenApiFile,
      generatorConfig: generatorConfig,
      outputDirectory: fullOutput,
    );
    _copyGeneratedLibTree(fullOutput, generatedClientRoot);

    // 阶段 2（过滤）:openapi-generator-cli 7.x 的 --global-property 只接受
    // 单值 apis，因此每个过滤客户端（TodayAnalysis、Reports 等）各跑一次
    // 生成再合并拷贝，覆盖阶段 1 的对应文件（api 文件 + models 清单列出的
    // 模型；请求体/内联响应模型同样按清单产出）。清单命名必须是生成器解析
    // 出的原始 schema 名（components.schemas 键，或 InlineModelResolver 对
    // 内联 schema 起的 <parent>_<property> 名）；openapi-generator 对清单里
    // 不存在的名字是静默忽略，因此每次过滤生成后由
    // _verifyFilteredModelsProduced 断言每个清单名都产出了对应模型文件——
    // 合同漂移（改名/删 schema）会在此 fail-fast，而不是静默埋雷。新增 API
    // 面只需在 _filteredClients 里加一条配置（并把该客户端用到的模型补进
    // 对应清单）。
    for (final client in _filteredClients) {
      final output = await Directory.systemTemp.createTemp(
        'luminous-openapi-${client.apis.toLowerCase()}-',
      );
      filteredOutputs.add(output);
      await _generateFilteredApiClient(
        context,
        openApiFile: sanitizedOpenApiFile,
        generatorConfig: generatorConfig,
        outputDirectory: output,
        apis: client.apis,
        models: client.models,
      );
      _verifyFilteredModelsProduced(
        sliceName: client.apis,
        models: client.models,
        outputDirectory: output,
      );
      _copyGeneratedFile(
        output,
        generatedClientRoot,
        'lib/src/api/${client.apiFile}',
      );
      _copyGeneratedModels(output, generatedClientRoot);
    }
    await _generateSupportingFiles(
      context,
      openApiFile: sanitizedOpenApiFile,
      generatorConfig: generatorConfig,
      outputDirectory: supportingOutput,
    );

    _copyGeneratedFile(
      supportingOutput,
      generatedClientRoot,
      'lib/lucent_api.dart',
    );
    _copyGeneratedFile(
      supportingOutput,
      generatedClientRoot,
      'lib/src/deserialize.dart',
    );
  } finally {
    for (final output in filteredOutputs) {
      await output.delete(recursive: true);
    }
    await supportingOutput.delete(recursive: true);
    await fullOutput.delete(recursive: true);
    await sanitizedOpenApiDir.delete(recursive: true);
  }

  await runLoggedCommand(
    'dart',
    ['pub', 'get'],
    workingDirectory: generatedClientRoot,
    stepName: 'dart pub get (generated/lucent_api)',
  );
  stdout.writeln('');

  await runLoggedCommand(
    'dart',
    ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
    workingDirectory: generatedClientRoot,
    stepName:
        'dart run build_runner build --delete-conflicting-outputs '
        '(generated/lucent_api)',
    maxRetries: 1,
  );
  stdout.writeln('');

  // Format generated code so that diffs only show semantic changes,
  // not formatting drift from the generator.
  await runLoggedCommand(
    'dart',
    ['format', generatedClientRoot.path],
    workingDirectory: context.repoRoot,
    stepName: 'dart format generated/lucent_api',
  );
  stdout.writeln('');
}

File _sanitizePrimitiveUnions(File source, Directory outputDir) {
  final decoded = jsonDecode(source.readAsStringSync());
  const primitiveTypes = {'boolean', 'string', 'number', 'integer'};

  void walk(dynamic node) {
    if (node is Map<String, dynamic>) {
      for (final key in const ['anyOf', 'oneOf']) {
        final branches = node[key];
        if (branches is List &&
            branches.isNotEmpty &&
            branches.every(
              (branch) =>
                  branch is Map<String, dynamic> &&
                  primitiveTypes.contains(branch['type']) &&
                  !branch.containsKey(r'$ref'),
            )) {
          node.remove(key);
        }
      }
      // dart-dio renders an enum property's `default` as
      // `const EnumType._('value')`, which is invalid Dart for a Dart enum.
      // Dropping the default in the generation-only view keeps the field
      // optional without changing the wire contract.
      if (node.containsKey('enum') && node.containsKey('default')) {
        node.remove('default');
      }
      for (final value in node.values) {
        walk(value);
      }
      return;
    }
    if (node is List) {
      for (final item in node) {
        walk(item);
      }
    }
  }

  walk(decoded);
  final out = File(
    '${outputDir.path}${Platform.pathSeparator}openapi.generation.json',
  );
  out.writeAsStringSync(jsonEncode(decoded));
  return out;
}

Future<void> _generateFilteredApiClient(
  ToolContext context, {
  required File openApiFile,
  required File generatorConfig,
  required Directory outputDirectory,
  required String apis,
  required List<String> models,
}) async {
  final modelList = models.join(':');
  await runLoggedCommand(
    'openapi-generator-cli',
    [
      'generate',
      '-i',
      openApiFile.path,
      '-g',
      'dart-dio',
      '-o',
      outputDirectory.path,
      '-c',
      generatorConfig.path,
      '--global-property=apis=$apis,models=$modelList',
      '--global-property=modelDocs=false,apiDocs=false,modelTests=false,apiTests=false',
    ],
    workingDirectory: context.repoRoot,
    stepName: 'openapi-generator (filtered $apis client)',
  );
  stdout.writeln('');
}

/// Fail-fast guard for one filtered generation: openapi-generator 7.x
/// *silently ignores* model names in `models=` that do not resolve against the
/// current spec, so a stale/renamed entry would otherwise pass with exit 0 and
/// leave the tracked client silently depending on the stage-1 (full) copy.
/// After [Directory] [outputDirectory] was produced by
/// [_generateFilteredApiClient], assert that every listed raw schema name
/// actually emitted its model file under `lib/src/model/`.
void _verifyFilteredModelsProduced({
  required String sliceName,
  required List<String> models,
  required Directory outputDirectory,
}) {
  final missing = <String>[];
  for (final rawName in models) {
    final expectedFile = '${generatedModelFileName(rawName)}.dart';
    final file = File(
      '${outputDirectory.path}${Platform.pathSeparator}lib'
      '${Platform.pathSeparator}src${Platform.pathSeparator}model'
      '${Platform.pathSeparator}$expectedFile',
    );
    if (!file.existsSync()) {
      missing.add('$rawName → $expectedFile');
    }
  }
  if (missing.isNotEmpty) {
    throw StateError(
      'Filtered client "$sliceName": openapi-generator did not produce model '
      'files for ${missing.length} of ${models.length} listed schema(s). '
      'These names are stale or drifted from the OpenAPI contract and were '
      'silently ignored by the generator:\n'
      '  ${missing.join('\n  ')}\n'
      'Update the corresponding model list in scripts/contract/bootstrap.dart '
      'to the current raw schema names (components.schemas keys or '
      'InlineModelResolver names such as <Controller>_<action>_v1_request).',
    );
  }
}

/// Expected basename of the model file the dart-dio generator writes for the
/// raw schema name [rawName] (a components.schemas key, or the name the
/// InlineModelResolver assigned to an inline schema). Mirrors the generator's
/// naming pipeline: segment-capitalize to the Dart class name, then split
/// camel boundaries into snake_case.
///
/// 依赖 openapi-generator-cli 7.x 的 dart-dio 命名（当前 7.25.0，见
/// openapitools.json）：`<parent>_<property>` 内联名 → 类名 → snake_case
/// 文件名的两条 `replaceAllMapped` 正则与生成器实现耦合。升级生成器后必须
/// 重跑 test/scripts/model_naming_test.dart（该测试把六个切片的全部清单名
/// 锚定到 generated/lucent_api/lib/src/model 的真实产物），否则 bootstrap
/// 的过滤生成护栏会在文件名失配时 fail-fast 误报。
String generatedModelFileName(String rawName) {
  final className = rawName
      .split('_')
      .map(
        (segment) => segment.isEmpty
            ? segment
            : segment[0].toUpperCase() + segment.substring(1),
      )
      .join();
  var underscored = className.replaceAllMapped(
    RegExp(r'([a-z0-9])([A-Z])'),
    (match) => '${match[1]}_${match[2]}',
  );
  underscored = underscored.replaceAllMapped(
    RegExp(r'([A-Z]+)([A-Z][a-z])'),
    (match) => '${match[1]}_${match[2]}',
  );
  return underscored.toLowerCase();
}

/// Runs one full dart-dio generation (all apis + models + supporting files)
/// with docs/tests disabled. The raw output is copied into the tracked client
/// by [_copyGeneratedLibTree], which applies the same normalization as the
/// filtered copies. Model tests stay disabled: the current generator's test
/// templates use null-aware element syntax that would rewrite the tracked
/// test snapshot and break parsing under the repo's pinned SDK.
Future<void> _generateFullApiClient(
  ToolContext context, {
  required File openApiFile,
  required File generatorConfig,
  required Directory outputDirectory,
}) async {
  await runLoggedCommand(
    'openapi-generator-cli',
    [
      'generate',
      '-i',
      openApiFile.path,
      '-g',
      'dart-dio',
      '-o',
      outputDirectory.path,
      '-c',
      generatorConfig.path,
      '--global-property=modelDocs=false,apiDocs=false,modelTests=false,apiTests=false',
    ],
    workingDirectory: context.repoRoot,
    stepName: 'openapi-generator (full client)',
  );
  stdout.writeln('');
}

/// Copies every non-generated Dart file under the full regen output's `lib/`
/// into the tracked client, applying [_normalizeGeneratedDart]. Generator
/// template files outside `lib/` (pubspec.yaml, .gitignore, README, ...) are
/// deliberately not copied so the tracked SDK constraint and ignore rules are
/// preserved.
void _copyGeneratedLibTree(Directory sourceRoot, Directory targetRoot) {
  final sourceLib = Directory('${sourceRoot.path}${Platform.pathSeparator}lib');
  if (!sourceLib.existsSync()) {
    throw StateError('OpenAPI generator did not produce lib sources.');
  }

  for (final entity in sourceLib.listSync(recursive: true)) {
    if (entity is! File ||
        !entity.path.endsWith('.dart') ||
        entity.path.endsWith('.g.dart')) {
      continue;
    }
    final relative = entity.path
        .substring(sourceLib.path.length + 1)
        .replaceAll(Platform.pathSeparator, '/');
    _copyGeneratedFile(sourceRoot, targetRoot, 'lib/$relative');
  }
}

Future<void> _generateSupportingFiles(
  ToolContext context, {
  required File openApiFile,
  required File generatorConfig,
  required Directory outputDirectory,
}) async {
  for (final supportingFile in const ['lucent_api.dart', 'deserialize.dart']) {
    await runLoggedCommand(
      'openapi-generator-cli',
      [
        'generate',
        '-i',
        openApiFile.path,
        '-g',
        'dart-dio',
        '-o',
        outputDirectory.path,
        '-c',
        generatorConfig.path,
        '--global-property=models,apis,supportingFiles=$supportingFile',
        '--global-property=modelDocs=false,apiDocs=false,modelTests=false,apiTests=false',
      ],
      workingDirectory: context.repoRoot,
      stepName: 'openapi-generator (supporting $supportingFile)',
    );
  }
  stdout.writeln('');
}

void _copyGeneratedFile(
  Directory sourceRoot,
  Directory targetRoot,
  String relativePath,
) {
  final normalizedPath = relativePath.replaceAll('/', Platform.pathSeparator);
  final source = File(
    '${sourceRoot.path}${Platform.pathSeparator}$normalizedPath',
  );
  if (!source.existsSync()) {
    throw StateError('OpenAPI generator did not produce ${source.path}');
  }

  final target = File(
    '${targetRoot.path}${Platform.pathSeparator}$normalizedPath',
  );
  target.parent.createSync(recursive: true);
  target.writeAsStringSync(_normalizeGeneratedDart(source.readAsStringSync()));
}

void _copyGeneratedModels(Directory sourceRoot, Directory targetRoot) {
  final sourceDirectory = Directory(
    '${sourceRoot.path}${Platform.pathSeparator}lib'
    '${Platform.pathSeparator}src${Platform.pathSeparator}model',
  );
  if (!sourceDirectory.existsSync()) {
    throw StateError('OpenAPI generator did not produce model sources.');
  }

  for (final entity in sourceDirectory.listSync()) {
    if (entity is! File ||
        !entity.path.endsWith('.dart') ||
        entity.path.endsWith('.g.dart')) {
      continue;
    }
    final target = File(
      '${targetRoot.path}${Platform.pathSeparator}lib'
      '${Platform.pathSeparator}src${Platform.pathSeparator}model'
      '${Platform.pathSeparator}${entity.uri.pathSegments.last}',
    );
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(
      _normalizeGeneratedDart(entity.readAsStringSync()),
    );
  }
}

String _normalizeGeneratedDart(String source) {
  final lines = source.split('\n');
  lines.removeWhere(
    (line) => line.trimLeft().startsWith('unknownEnumValue: List<'),
  );
  return lines.join('\n');
}

Future<void> _buildAppCodegen(ToolContext context) async {
  await runLoggedCommand(
    'flutter',
    ['gen-l10n'],
    workingDirectory: context.repoRoot,
    stepName: 'flutter gen-l10n',
  );
  stdout.writeln('');

  // 生成 pub 依赖许可清单（About 页「第三方依赖许可」）。必须在 pub get 之后：
  // 生成器读的是 pubspec.lock。
  //
  // `-i flutter` 是必需的绕行：dart_pubspec_licenses 3.0.12 硬编码读
  // `$FLUTTER_ROOT/version`（lib/src/package.dart），而 Flutter 3.47.1 起该文件
  // 已不存在（版本信息移到 `bin/cache/flutter.version.json`），不忽略 SDK 的
  // `flutter` 条目会直接抛 PathNotFoundException。忽略它不影响本页语义——
  // Flutter 框架自身的许可由内置 `showLicensePage` 负责，两页互补。
  await runLoggedCommand(
    'dart',
    [
      'run',
      'dart_pubspec_licenses:generate',
      '-o',
      'lib/oss_licenses.dart',
      '-i',
      'flutter',
    ],
    workingDirectory: context.repoRoot,
    stepName: 'dart run dart_pubspec_licenses:generate',
  );
  stdout.writeln('');

  // 根构建的 source 排除了 `generated/lucent_api/**`（build.yaml），但上一次
  // 构建写下的 `.dart_tool/build/asset_graph.json` 里还留着子包产物。build_runner
  // 的增量清理会去删这些"不属于当前构建"的资产，直接抛
  // `InvalidOutputException: Tried to delete from package not in the build`。
  //
  // 以前靠 `maxRetries: 1` 撞过去（第一次失败清空了图，重试就过了），但那只是
  // 把必然发生的问题藏起来，而且每次都要白跑一遍完整构建。这里在构建前把子包的
  // 资产图删掉：增量信息没了等于全量重建，这正是我们要的语义——生成物本来就刚
  // 被 `_buildClient` 整树重写过。
  await _dropStaleSubpackageAssets(context.repoRoot);

  await runLoggedCommand(
    'dart',
    ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
    workingDirectory: context.repoRoot,
    stepName: 'dart run build_runner build --delete-conflicting-outputs',
  );
  stdout.writeln('');

  await _buildLlamaNativeCodegen(context);
}

/// `pkgs/llama_native` 的 `error.dart` 由 flutter_rust_bridge 生成，并声明
/// `part 'error.freezed.dart'`。`*.freezed.dart` 被 gitignore，根包的
/// build_runner 也不会给 path 依赖生成这份 part。web / android / ios 一旦编译到
/// 该库（`lib/main.dart` 会进到它）就因找不到 part 失败。
Future<void> _buildLlamaNativeCodegen(ToolContext context) async {
  final packageRoot = Directory(
    '${context.repoRoot.path}${Platform.pathSeparator}pkgs'
    '${Platform.pathSeparator}llama_native',
  );
  await runLoggedCommand(
    'flutter',
    ['pub', 'get'],
    workingDirectory: packageRoot,
    stepName: 'flutter pub get (pkgs/llama_native)',
  );
  stdout.writeln('');
  await runLoggedCommand(
    'dart',
    ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
    workingDirectory: packageRoot,
    stepName:
        'dart run build_runner build --delete-conflicting-outputs '
        '(pkgs/llama_native)',
  );
}

/// 删掉根构建资产图里属于子包（`generated/lucent_api`）的记录。
///
/// 只动 `.dart_tool/build/`（本地产物缓存，committed 之外的东西）；文件不存在
/// 或没有子包记录时直接返回，不制造额外 IO。
Future<void> _dropStaleSubpackageAssets(Directory repoRoot) async {
  final graphFile = File(
    '${repoRoot.path}${Platform.pathSeparator}.dart_tool'
    '${Platform.pathSeparator}build${Platform.pathSeparator}asset_graph.json',
  );
  if (!graphFile.existsSync()) return;

  final raw = await graphFile.readAsString();
  if (!raw.contains('lucent_api|')) return;

  // 最简单的正确做法：整份图删掉，逼迫 build_runner 全量重建。手改 JSON 需要
  // 同步维护 checksum 与反向索引，成本远高于一次全量构建。
  await graphFile.delete();
  stdout.writeln(
    'Removed stale build asset graph (it referenced the excluded '
    'generated/lucent_api package).',
  );
  stdout.writeln('');
}

_ParsedArgs _parseArgs(List<String> args) {
  String? openApiPath;
  var showHelp = false;
  var skipClient = false;
  var skipPubGet = false;
  var skipAppCodegen = false;

  for (var index = 0; index < args.length; index += 1) {
    final argument = args[index];
    if (argument == '--help' || argument == '-h') {
      showHelp = true;
      continue;
    }
    if (argument == '--skip-client') {
      skipClient = true;
      continue;
    }
    if (argument == '--skip-pub-get') {
      skipPubGet = true;
      continue;
    }
    if (argument == '--skip-app-codegen') {
      skipAppCodegen = true;
      continue;
    }
    if (argument == '--openapi') {
      if (index + 1 >= args.length) {
        throw const FormatException('Missing value for argument: --openapi');
      }
      openApiPath = args[index + 1];
      index += 1;
      continue;
    }
    if (argument.startsWith('--openapi=')) {
      final value = argument.substring('--openapi='.length);
      if (value.isEmpty) {
        throw const FormatException('Missing value for argument: --openapi');
      }
      openApiPath = value;
      continue;
    }
    throw FormatException('Unexpected argument: $argument');
  }

  return _ParsedArgs(
    openApiPath: openApiPath,
    showHelp: showHelp,
    skipClient: skipClient,
    skipPubGet: skipPubGet,
    skipAppCodegen: skipAppCodegen,
  );
}

class _ParsedArgs {
  const _ParsedArgs({
    required this.openApiPath,
    required this.showHelp,
    required this.skipClient,
    required this.skipPubGet,
    required this.skipAppCodegen,
  });

  final String? openApiPath;
  final bool showHelp;
  final bool skipClient;
  final bool skipPubGet;
  final bool skipAppCodegen;
}

const _usage = '''
Usage: dart run scripts/contract/bootstrap.dart [options]

Options:
  --openapi <path>        Use an explicit Lucent OpenAPI file path.
  --skip-client           Skip generated/lucent_api pub get + build_runner.
  --skip-pub-get          Skip root flutter pub get.
  --skip-app-codegen      Skip flutter gen-l10n, root build_runner, and
                          pkgs/llama_native freezed generation.
  --help                  Show this help text.
''';

// 过滤清单命名口径：openapi-generator 7.x 的 --global-property=models= 只接受
// 生成器解析出的「原始 schema 名」——components.schemas 键（PascalCase，如
// TodayAnalysisReadResponseDto），以及 InlineModelResolver 给内联 schema 起的
// 名（下划线小驼峰，如 TodayAnalysisController_refresh_v1_request、
// TodayAnalysisReadResponseDto_analysis_bullets_inner）。类名 / 文件名都不是
// 可接受的等价写法（写错即被静默忽略）。清单内容 = 该切片 API 的 model import
// 闭包（见 _filteredClients 下的机制注释），逐名校验交给生成后的
// _verifyFilteredModelsProduced。
const todayAnalysisModels = [
  'AnalysisAsyncResultData',
  'AnalysisAsyncResultDataAnalysis',
  'AnalysisAsyncResultDataAnalysisBullets',
  'AnalysisAsyncResultDataAnalysisMetrics',
  'AnalysisAsyncResultDataAnalysisMetricsObservedMetric',
  'AnalysisAsyncResultDataBullets',
  'AnalysisAsyncResultDataMetrics',
  'AnalysisAsyncResultDataMetricsObservedMetric',
  'AnalysisAsyncStatusData',
  'AnalysisData',
  'AnalysisDataBullets',
  'AnalysisDataMetrics',
  'AnalysisDataMetricsObservedMetric',
  'AnalysisReadData',
  'AnalysisReadDataAnalysis',
  'AnalysisReadDataAnalysisBullets',
  'AnalysisReadDataAnalysisMetrics',
  'AnalysisReadDataAnalysisMetricsObservedMetric',
  'AnalysisReadResponse',
  'AnalysisReadResponseAnalysis',
  'AnalysisReadResponseAnalysisBullets',
  'AnalysisReadResponseAnalysisMetrics',
  'AnalysisReadResponseAnalysisMetricsObservedMetric',
  'AnalysisRefreshPendingData',
  'AnalysisRefreshReadyData',
  'AnalysisRefreshReadyDataAnalysis',
  'AnalysisRefreshReadyDataAnalysisBullets',
  'AnalysisRefreshReadyDataAnalysisMetrics',
  'AnalysisRefreshReadyDataAnalysisMetricsObservedMetric',
  'EnqueueAnalysisGenerationRequest',
  'GenerateRequest',
  'GenerateStreamRequest',
  'RefreshTodayAnalysisRequest',
  'TodayRecommendationItem',
];

const reviewModels = [
  'ClinicSummaryExportJobResponse',
  'ClinicSummaryResponse',
  'ClinicSummaryResponseAllergies',
  'ClinicSummaryResponseConditions',
  'ClinicSummaryResponseCoverage',
  'ClinicSummaryResponseCoverageCheckIns',
  'ClinicSummaryResponseCoverageDose',
  'ClinicSummaryResponseCoverageSleep',
  'ClinicSummaryResponseCoverageWater',
  'ClinicSummaryResponseCurrentMedicines',
  'ClinicSummaryResponseNoteEntries',
  'ClinicSummaryResponseProfile',
  'ClinicSummaryResponseSleepEntries',
  'ClinicSummaryResponseWaterEntries',
  'ClinicSummaryShareListResponse',
  'ClinicSummaryShareListResponseItems',
  'ClinicSummaryShareListResponseItemsScope',
  'ClinicSummaryShareResponse',
  'ClinicSummaryShareResponseScope',
  'DownloadClinicSummaryPdfRequest',
  'EnqueueClinicSummaryPdfExportRequest',
  'EnqueueSummaryGenerationRequest',
  'EventReviewData',
  'EventReviewDataCoverage',
  'EventReviewDataCoverageCheckIns',
  'EventReviewDataCoverageCheckInsTodayCheckIn',
  'EventReviewDataCoverageRecords',
  'EventReviewDataCoverageDoseLogs',
  'EventReviewDataEvent',
  'EventReviewDataSections',
  'EventReviewDataSectionsCompletedActions',
  'EventReviewDataSectionsCompletedActionsFacts',
  'EventReviewDataSectionsKeyChanges',
  'EventReviewDataSectionsKeyChangesFacts',
  'EventReviewDataSectionsNextStep',
  'EventReviewDataSectionsNextStepFacts',
  'EventReviewDataSectionsWhatHappened',
  'EventReviewDataSectionsWhatHappenedFacts',
  'EventReviewDataSourceTimestamps',
  'EventReviewListResponse',
  'EventReviewListResponseItems',
  'EventReviewResponse',
  'EventReviewResponseCoverage',
  'EventReviewResponseCoverageCheckIns',
  'EventReviewResponseCoverageCheckInsTodayCheckIn',
  'EventReviewResponseCoverageRecords',
  'EventReviewResponseCoverageDoseLogs',
  'EventReviewResponseEvent',
  'EventReviewResponseSections',
  'EventReviewResponseSectionsCompletedActions',
  'EventReviewResponseSectionsCompletedActionsFacts',
  'EventReviewResponseSectionsKeyChanges',
  'EventReviewResponseSectionsKeyChangesFacts',
  'EventReviewResponseSectionsNextStep',
  'EventReviewResponseSectionsNextStepFacts',
  'EventReviewResponseSectionsWhatHappened',
  'EventReviewResponseSectionsWhatHappenedFacts',
  'EventReviewResponseSourceTimestamps',
  'GenerateSummaryRequest',
  'GenerateSummaryStreamRequest',
  'PreviewClinicSummaryRequest',
  'ReportDashboardResponse',
  'ReportDashboardResponseFindings',
  'ReportDashboardResponseMetrics',
  'ReportDashboardResponseMetricsObservedMetric',
  'ReportDashboardResponsePatterns',
  'ReportDashboardResponseTrends',
  'ReportDashboardResponseTrendsObservedMetric',
  'ReportSummaryAsyncResponseData',
  'ReportSummaryAsyncResponseDataResult',
  'ReportSummaryAsyncResponseDataResultCoverage',
  'ReportSummaryAsyncResponseDataResultCoverageMedication',
  'ReportSummaryAsyncResponseDataResultCoverageSleep',
  'ReportSummaryAsyncResponseDataResultCoverageWater',
  'ReportSummaryAsyncResponseDataResultLowRiskAction',
  'ReportSummaryAsyncResponseDataResultObservedPattern',
  'ReportSummaryResponse',
  'ReportSummaryResponseCoverage',
  'ReportSummaryResponseCoverageMedication',
  'ReportSummaryResponseCoverageSleep',
  'ReportSummaryResponseCoverageWater',
  'ReportSummaryResponseLowRiskAction',
  'ReportSummaryResponseObservedPattern',
  'ReportSummaryStreamResponse',
  'ReportSummaryStreamResponseCoverage',
  'ReportSummaryStreamResponseCoverageMedication',
  'ReportSummaryStreamResponseCoverageSleep',
  'ReportSummaryStreamResponseCoverageWater',
  'ReportSummaryStreamResponseLowRiskAction',
  'ReportSummaryStreamResponseObservedPattern',
  'ShareClinicSummaryRequest',
];

const productEventsModels = [
  'FunnelResponse',
  'FunnelResponseDaily',
  'FunnelResponseOptional',
  'FunnelResponseTotals',
  'FunnelResponseWindow',
  'ProblemDetailsDto',
  'RecordBatchRequest',
  'RecordBatchRequestEvents',
];

const notificationsModels = [
  'CreateNotificationRequest',
  'NotificationDetailResponse',
  'NotificationListResponse',
  'NotificationListResponseItems',
  'ProblemDetailsDto',
  'UnreadCountResponse',
];

const userSettingsModels = [
  'ProblemDetailsDto',
  'UpdateSettingsRequest',
  'UpdateSettingsRequestAssistantContext',
  'UserSettingsResponse',
  'UserSettingsResponseAssistantContext',
];

const reminderDeliveriesModels = [
  'LocalCapabilityResponse',
  'ProblemDetailsDto',
  'RecordReceiptRequest',
  'ReminderDeliveryListResponse',
  'ReminderDeliveryListResponseItems',
  'ReminderDeliveryReceiptResponse',
  'ReminderDeliveryReceiptResponseItem',
  'ReportLocalCapabilityRequest',
];

/// 过滤客户端的数据驱动配置：每一条对应一次 openapi-generator 过滤生成
/// 及一个 API 文件 + 一组模型的拷贝。新增合同面只需在此追加一条。
///
/// 每个 [models] 清单 = 该切片 API 的 model import 闭包（api 文件直接引用 +
/// 模型文件间传递引用），且必须使用生成器解析出的原始 schema 名（见各常量
/// 顶部注释）。清单与当前合同不同步（旧 *Dto 名、漏加新请求模型）时，
/// _verifyFilteredModelsProduced 会在该切片过滤生成后 fail-fast。
const _filteredClients = <({String apis, String apiFile, List<String> models})>[
  (
    apis: 'TodayAnalysis',
    apiFile: 'today_analysis_api.dart',
    models: todayAnalysisModels,
  ),
  (apis: 'Reports', apiFile: 'reports_api.dart', models: reviewModels),
  (
    apis: 'ProductEvents',
    apiFile: 'product_events_api.dart',
    models: productEventsModels,
  ),
  (
    apis: 'Notifications',
    apiFile: 'notifications_api.dart',
    models: notificationsModels,
  ),
  (
    apis: 'UserSettings',
    apiFile: 'user_settings_api.dart',
    models: userSettingsModels,
  ),
  (
    apis: 'ReminderDeliveries',
    apiFile: 'reminder_deliveries_api.dart',
    models: reminderDeliveriesModels,
  ),
];
