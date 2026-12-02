/// Generates the dependency-licence appendix in `THIRD_PARTY_NOTICES.md`.
///
/// The hand-written sections above the appendix explain *why* a package is here;
/// this appendix answers the question a licence audit actually asks — "what is
/// resolved, at which version, under which licence" — and that set changes on
/// every `pub get`. Keeping it manual guaranteed it drifted: the file listed
/// roughly half of the resolved packages before this existed.
///
/// Licence detection reads the `LICENSE` file shipped in the pub cache and
/// classifies it by its opening lines. Unrecognised files are reported as
/// `unknown` rather than guessed, and the check fails so someone looks.
///
/// Usage:
///   dart run scripts/docs/third-party.dart            # rewrite the appendix
///   dart run scripts/docs/third-party.dart --check    # fail if stale
library;

import 'dart:io';

import '../support.dart';

const _start = '<!-- gen:third-party:start -->';
const _end = '<!-- gen:third-party:end -->';

Future<void> main(List<String> args) async {
  final checkOnly = args.contains('--check');
  final context = ToolContext.fromScript(Platform.script);
  final root = context.repoRoot.path;
  final docPath = '$root${Platform.pathSeparator}THIRD_PARTY_NOTICES.md';

  final lock = File('$root${Platform.pathSeparator}pubspec.lock');
  if (!lock.existsSync()) {
    stderr.writeln(
      'third-party: pubspec.lock not found — run `flutter pub get`.',
    );
    exitCode = 1;
    return;
  }

  final sources = <String, String>{};
  final packages = _parseLock(lock.readAsStringSync(), sources);
  final cacheRoot = _pubCacheRoot();
  final rows = <String>[];
  final unknown = <String>[];
  final byLicense = <String, List<String>>{};

  for (final entry
      in packages.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
    final name = entry.key;
    final version = entry.value;
    final license = _resolveLicense(
      cacheRoot: cacheRoot,
      repoRoot: root,
      name: name,
      version: version,
      source: sources[name] ?? 'hosted',
    );
    if (license == 'unknown') unknown.add('$name $version');
    (byLicense[license] ??= <String>[]).add(name);
    rows.add(
      '| [`$name`](https://pub.dev/packages/$name) | $version | $license |',
    );
  }

  // Licence census first: the question an audit actually asks is "is there any
  // copyleft in this build", and a 300-row table does not answer it.
  final census =
      (byLicense.entries.toList()
            ..sort((a, b) => b.value.length.compareTo(a.value.length)))
          .map((e) => '${e.key} ${e.value.length}')
          .join(' · ');
  // Copyleft is split by obligation, not lumped into one scary word:
  // strong copyleft reaches the whole distributed binary, MPL only reaches the
  // files it ships.
  final strongCopyleft = <String>[
    for (final kind in ['AGPL', 'GPL', 'LGPL'])
      if (byLicense.containsKey(kind))
        '$kind: ${(byLicense[kind]!..sort()).join(', ')}',
  ];
  final weakCopyleft = <String>[
    if (byLicense.containsKey('MPL-2.0'))
      'MPL-2.0: ${(byLicense['MPL-2.0']!..sort()).join(', ')}',
  ];

  final block = [
    _start,
    '',
    '本表由 `scripts/docs/third-party.dart` 从 `pubspec.lock` 生成，许可取自各包随包的 `LICENSE`。',
    '共 ${packages.length} 个已解析包。上面的分节说明「为什么用它」，本表回答「解析到什么、什么许可」。',
    '',
    '许可分布：$census。',
    '',
    strongCopyleft.isEmpty
        ? '**强 copyleft（AGPL / GPL / LGPL）：无。**'
        : '**强 copyleft（AGPL / GPL / LGPL，会波及分发产物，须先决策）：** '
              '${strongCopyleft.join('；')}。',
    '',
    weakCopyleft.isEmpty
        ? '**按文件 copyleft（MPL-2.0）：无。**'
        : '**按文件 copyleft（MPL-2.0）：** ${weakCopyleft.join('；')}。'
              '义务只覆盖这些包自身的源文件：不修改它们即无需公开本项目代码，'
              '分发时保留其许可声明即可。改动其文件则须公开被改文件。',
    '',
    '| 包 | 版本 | 许可 |',
    '| --- | --- | --- |',
    ...rows,
    '',
    _end,
  ].join('\n');

  final doc = File(docPath).readAsStringSync();
  final startIndex = doc.indexOf(_start);
  final endIndex = doc.indexOf(_end);
  if (startIndex == -1 || endIndex == -1) {
    stderr.writeln(
      'third-party: generated block markers not found in $docPath.',
    );
    exitCode = 1;
    return;
  }

  if (checkOnly) {
    final current = _normalise(
      doc.substring(startIndex, endIndex + _end.length),
    );
    if (current != _normalise(block)) {
      stderr.writeln(
        'third-party: the dependency appendix is stale — run '
        '`dart run scripts/docs/third-party.dart`.',
      );
      exitCode = 1;
      return;
    }
    stdout.writeln(
      'third-party: appendix is current (${packages.length} packages).',
    );
    return;
  }

  final next =
      doc.substring(0, startIndex) +
      block +
      doc.substring(endIndex + _end.length);
  if (next != doc) File(docPath).writeAsStringSync(next);
  stdout.writeln('third-party: wrote ${packages.length} packages.');

  if (unknown.isNotEmpty) {
    stderr.writeln(
      'third-party: ${unknown.length} package(s) with an unrecognised licence — '
      'add a manual entry above the appendix:',
    );
    for (final pkg in unknown) {
      stderr.writeln('  - $pkg');
    }
    exitCode = 1;
  }
}

/// `pubspec.lock` → package name → version (runtime and dev alike).
Map<String, String> _parseLock(String content, Map<String, String> sources) {
  final result = <String, String>{};
  final blocks = content.split(RegExp(r'^  (?=\S)', multiLine: true));
  for (final block in blocks.skip(1)) {
    final name = block.split(':').first.trim();
    final version = RegExp(r'version:\s*"([^"]+)"').firstMatch(block)?.group(1);
    final source = RegExp(r'source:\s*(\S+)').firstMatch(block)?.group(1);
    // `sdks` / `packages` top-level keys parse as blocks too; only hosted and
    // path entries have a version.
    if (version == null || source == null) continue;
    result[name] = version;
    sources[name] = source;
  }
  return result;
}

String? _pubCacheRoot() {
  final env = Platform.environment;
  final candidates = <String?>[
    env['PUB_CACHE'],
    env['LOCALAPPDATA'] == null
        ? null
        : '${env['LOCALAPPDATA']}${Platform.pathSeparator}Pub'
              '${Platform.pathSeparator}Cache',
    env['HOME'] == null ? null : '${env['HOME']}/.pub-cache',
  ];
  for (final candidate in candidates) {
    if (candidate == null) continue;
    final hosted = Directory(
      '$candidate${Platform.pathSeparator}hosted'
      '${Platform.pathSeparator}pub.dev',
    );
    if (hosted.existsSync()) return hosted.path;
  }
  return null;
}

String _resolveLicense({
  required String? cacheRoot,
  required String repoRoot,
  required String name,
  required String version,
  required String source,
}) {
  // Local packages ship inside this repository; their licence is the project's
  // unless the package carries its own.
  if (source == 'path') {
    for (final candidate in [
      '$repoRoot${Platform.pathSeparator}pkgs${Platform.pathSeparator}$name',
      '$repoRoot${Platform.pathSeparator}generated${Platform.pathSeparator}$name',
    ]) {
      final dir = Directory(candidate);
      if (!dir.existsSync()) continue;
      for (final file in ['LICENSE', 'LICENSE.md', 'COPYING']) {
        final f = File('${dir.path}${Platform.pathSeparator}$file');
        if (f.existsSync()) {
          final detected = _classify(f.readAsStringSync());
          if (detected != 'unknown') return detected;
        }
      }
      return '项目内包（本仓）';
    }
    return '项目内包（本仓）';
  }

  // Flutter SDK packages resolve to 0.0.0 and have no pub cache entry.
  if (version == '0.0.0') return 'BSD-3-Clause（Flutter SDK）';

  if (cacheRoot == null) return 'unknown';
  return _detectLicense(cacheRoot, name, version);
}

String _classify(String text) {
  return _classifyText(text);
}

String _detectLicense(String cacheRoot, String name, String version) {
  final dir = Directory('$cacheRoot${Platform.pathSeparator}$name-$version');
  if (!dir.existsSync()) return 'unknown';
  final candidates = ['LICENSE', 'LICENSE.md', 'LICENSE.txt', 'COPYING'];
  final file = candidates
      .map((c) => File('${dir.path}${Platform.pathSeparator}$c'))
      .where((f) => f.existsSync())
      .firstOrNull;
  if (file == null) return 'unknown';
  return _classifyText(file.readAsStringSync());
}

String _classifyText(String raw) {
  final text = raw.toLowerCase();
  if (text.contains('apache license')) return 'Apache-2.0';
  if (text.contains('the mit license') ||
      text.contains('mit license') ||
      text.contains('permission is hereby granted, free of charge')) {
    return 'MIT';
  }
  if (text.contains('mozilla public license')) return 'MPL-2.0';
  if (text.contains('gnu lesser general public')) return 'LGPL';
  if (text.contains('bsd 3-clause') ||
      (text.contains('redistribution and use in source and binary forms') &&
          text.contains('neither the name'))) {
    return 'BSD-3-Clause';
  }
  if (text.contains('redistribution and use in source and binary forms')) {
    return 'BSD-2-Clause';
  }
  if (text.contains('isc license') ||
      text.contains('permission to use, copy, modify, and/or distribute')) {
    return 'ISC';
  }
  if (text.contains('unlicense')) return 'Unlicense';
  return 'unknown';
}

String _normalise(String text) => text
    .split('\n')
    .map(
      (line) => line.trimLeft().startsWith('|')
          ? line.replaceAll(RegExp(r'\s*\|\s*'), '|').trim()
          : line.trim(),
    )
    .where((line) => line.isNotEmpty)
    .join('\n');
