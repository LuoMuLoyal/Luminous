import 'dart:io';

import '../support.dart';

/// Generates Luminous GraphQL plugin types and operation documents from
/// Lucent's exported SDL (`../Lucent/docs/reference/generated/schema.graphql`).
///
/// Usage:
///   dart run scripts/contract/generate_graphql.dart
///
/// Generated file: `lib/core/network/graphql/schema.g.dart` (do not hand-edit).
Future<void> main() async {
  final context = ToolContext.fromScript(Platform.script);
  final schemaFile = File(
    '${context.lucentRoot.path}${Platform.pathSeparator}docs'
    '${Platform.pathSeparator}reference${Platform.pathSeparator}generated'
    '${Platform.pathSeparator}schema.graphql',
  );
  if (!schemaFile.existsSync()) {
    stderr.writeln(
      'GraphQL schema not found: ${schemaFile.path}\n'
      "Run 'pnpm graphql:generate' in Lucent first.",
    );
    exitCode = 1;
    return;
  }

  final schema = _Schema.parse(schemaFile.readAsStringSync());
  final operations = <_Operation>[
    _Operation('query', 'listPluginDirectory', schema),
    _Operation('query', 'listPluginInstalls', schema),
    _Operation('mutation', 'savePluginInstall', schema),
  ];

  final usedTypes = <String>[];
  final usedEnums = <String>[];
  final seen = <String>{};
  void visitType(String name) {
    final definition = schema.types[name];
    if (definition == null || !seen.add(name)) return;
    if (definition is _EnumDefinition) {
      usedEnums.add(name);
      return;
    }
    usedTypes.add(name);
    for (final field in definition.fields.values) {
      for (final referenced in field.type.referencedNames) {
        visitType(referenced);
      }
    }
  }

  for (final operation in operations) {
    final root = schema.types[operation.rootType]!;
    final field = root.fields[operation.fieldName]!;
    for (final arg in field.args.values) {
      visitType(arg.type.baseName);
    }
    for (final referenced in field.type.referencedNames) {
      visitType(referenced);
    }
  }

  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// Source: ${schemaFile.path.replaceAll('\\', '/')}')
    ..writeln('// Generator: scripts/contract/generate_graphql.dart')
    ..writeln(
      '// ignore_for_file: lines_longer_than_80_chars, '
      'prefer_single_quotes, require_trailing_commas, '
      'type_annotate_public_apis, sort_constructors_first',
    )
    ..writeln();

  for (final enumName in usedEnums) {
    final definition = schema.types[enumName]! as _EnumDefinition;
    final dartNames = definition.values
        .map(_toLowerCamel)
        .toList(growable: false);
    buffer.writeln('enum $enumName {');
    for (var i = 0; i < definition.values.length; i += 1) {
      final comma = i == definition.values.length - 1 ? ';' : ',';
      buffer.writeln("  ${dartNames[i]}('${definition.values[i]}')$comma");
    }
    buffer
      ..writeln()
      ..writeln('  const $enumName(this.wire);')
      ..writeln('  final String wire;')
      ..writeln()
      ..writeln('  static $enumName fromJson(Object? value) {')
      ..writeln('    return switch (value) {');
    for (var i = 0; i < definition.values.length; i += 1) {
      buffer.writeln(
        "      '${definition.values[i]}' => $enumName.${dartNames[i]},",
      );
    }
    buffer
      ..writeln(
        "      _ => throw FormatException('Unknown $enumName: \$value'),",
      )
      ..writeln('    };')
      ..writeln('  }')
      ..writeln('}')
      ..writeln();
  }

  for (final typeName in usedTypes) {
    final definition = schema.types[typeName]!;
    final isInput = definition is _InputDefinition;
    final fields = definition.fields.values.toList(growable: false);
    if (isInput) {
      buffer.writeln('class $typeName {');
      buffer.writeln('  const $typeName({');
      for (final field in fields) {
        final named = _dartFieldName(field.name);
        final required = field.type.isNonNull ? 'required ' : '';
        buffer.writeln('    ${required}this.$named,');
      }
      buffer
        ..writeln('  });')
        ..writeln();
      for (final field in fields) {
        buffer.writeln(
          '  final ${_dartType(field.type)} ${_dartFieldName(field.name)};',
        );
      }
      buffer
        ..writeln()
        ..writeln('  Map<String, dynamic> toJson() => {');
      for (final field in fields) {
        final named = _dartFieldName(field.name);
        final value = _toJsonExpr(named, field.type, schema);
        if (field.type.isNonNull) {
          buffer.writeln("    '${field.name}': $value,");
        } else {
          buffer.writeln("    if ($named != null) '${field.name}': $value,");
        }
      }
      buffer
        ..writeln('  };')
        ..writeln('}')
        ..writeln();
      continue;
    }

    buffer.writeln('class $typeName {');
    buffer.writeln('  const $typeName({');
    for (final field in fields) {
      final named = _dartFieldName(field.name);
      final required = field.type.isNonNull ? 'required ' : '';
      buffer.writeln('    ${required}this.$named,');
    }
    buffer
      ..writeln('  });')
      ..writeln();
    for (final field in fields) {
      buffer.writeln(
        '  final ${_dartType(field.type)} ${_dartFieldName(field.name)};',
      );
    }
    buffer
      ..writeln()
      ..writeln(
        '  factory $typeName.fromJson(Map<String, dynamic> json) => $typeName(',
      );
    for (final field in fields) {
      final named = _dartFieldName(field.name);
      final expr = _fromJsonExpr("json['${field.name}']", field.type, schema);
      buffer.writeln('    $named: $expr,');
    }
    buffer
      ..writeln('  );')
      ..writeln('}')
      ..writeln();
  }

  buffer.writeln('abstract final class GraphqlDocuments {');
  buffer.writeln('  const GraphqlDocuments._();');
  buffer.writeln();
  for (final operation in operations) {
    final document = _renderDocument(operation, schema);
    buffer.writeln(
      '  static const ${operation.fieldName} = ${_quoteMulti(document)};',
    );
    buffer.writeln();
  }
  buffer.writeln('}');

  final outputFile = File(
    '${context.repoRoot.path}${Platform.pathSeparator}lib'
    '${Platform.pathSeparator}core${Platform.pathSeparator}network'
    '${Platform.pathSeparator}graphql${Platform.pathSeparator}schema.g.dart',
  );
  outputFile.parent.createSync(recursive: true);
  outputFile.writeAsStringSync(buffer.toString());
  final formatted = Process.runSync(Platform.resolvedExecutable, [
    'format',
    outputFile.path,
  ], workingDirectory: context.repoRoot.path);
  if (formatted.exitCode != 0) {
    stderr.writeln(formatted.stderr);
    stderr.writeln(formatted.stdout);
    exitCode = formatted.exitCode;
    return;
  }
  stdout.writeln('Generated ${outputFile.path}');
}

String _toLowerCamel(String value) {
  final parts = value
      .toLowerCase()
      .split(RegExp(r'[_\s-]+'))
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) return value;
  return parts.first +
      parts
          .skip(1)
          .map((part) => part[0].toUpperCase() + part.substring(1))
          .join();
}

String _dartFieldName(String name) =>
    name.startsWith('_') ? name.substring(1) : name;

String _dartType(_TypeRef type) {
  String result;
  if (type.isList) {
    result = 'List<${_dartType(type.itemType!)}>';
  } else {
    result = switch (type.baseName) {
      'String' || 'ID' => 'String',
      'Int' => 'int',
      'Float' => 'double',
      'Boolean' => 'bool',
      'JSON' => 'Object',
      final other => other,
    };
  }
  return type.isNonNull ? result : '$result?';
}

String _fromJsonExpr(String expression, _TypeRef type, _Schema schema) {
  String inner;
  if (type.isList) {
    final item = type.itemType!;
    final itemExpr = _fromJsonExpr('item', item, schema);
    inner =
        '($expression as List<dynamic>? ?? const []).map((dynamic item) => $itemExpr).toList(growable: false)';
  } else {
    final base = type.baseName;
    final definition = schema.types[base];
    if (definition is _EnumDefinition) {
      final call = '$base.fromJson($expression)';
      inner = type.isNonNull ? call : '$expression == null ? null : $call';
    } else if (definition is _ObjectDefinition) {
      final call =
          '$base.fromJson(Map<String, dynamic>.from($expression as Map))';
      inner = type.isNonNull ? call : '$expression == null ? null : $call';
    } else {
      final cast = switch (base) {
        'String' || 'ID' => '$expression as String',
        'Int' => '$expression as int',
        'Float' => '($expression as num).toDouble()',
        'Boolean' => '$expression as bool',
        'JSON' => expression,
        _ => expression,
      };
      inner = cast;
      if (!type.isNonNull &&
          (base == 'String' ||
              base == 'ID' ||
              base == 'Int' ||
              base == 'Float' ||
              base == 'Boolean')) {
        inner = '$expression == null ? null : $cast';
      }
    }
  }
  if (!type.isNonNull && !type.isList && inner.contains('? null :')) {
    return inner;
  }
  return type.isNonNull
      ? inner
      : type.isList && inner.startsWith('(')
      ? '$expression == null ? null : $inner'
      : inner;
}

String _toJsonExpr(String expression, _TypeRef type, _Schema schema) {
  if (type.isList) {
    final item = type.itemType!;
    return '$expression.map((dynamic item) => ${_toJsonExpr('item', item, schema)}).toList(growable: false)';
  }
  final base = type.baseName;
  final definition = schema.types[base];
  if (definition is _EnumDefinition) {
    return type.isNonNull ? '$expression.wire' : '$expression?.wire';
  }
  if (definition is _InputDefinition) {
    return type.isNonNull ? '$expression.toJson()' : '$expression?.toJson()';
  }
  return expression;
}

String _renderDocument(_Operation operation, _Schema schema) {
  final root = schema.types[operation.rootType]!;
  final field = root.fields[operation.fieldName]!;
  final keyword = operation.kind;
  final variables = field.args.values
      .map((arg) => '\$${arg.name}: ${_renderType(arg.type)}')
      .join(', ');
  final callArgs = field.args.values
      .map((arg) => '${arg.name}: \$${arg.name}')
      .join(', ');
  final varList = variables.isEmpty ? '' : '($variables)';
  final argList = callArgs.isEmpty ? '' : '($callArgs)';
  final selection = _renderSelection(field.type, schema, '  ');
  return '$keyword ${operation.fieldName}$varList {\n'
      '  ${operation.fieldName}$argList $selection\n'
      '}';
}

String _renderSelection(_TypeRef type, _Schema schema, String indent) {
  final base = type.isList ? type.itemType!.baseName : type.baseName;
  final definition = schema.types[base];
  if (definition == null ||
      definition is _EnumDefinition ||
      definition is _InputDefinition) {
    return '';
  }
  final inner = StringBuffer();
  inner.writeln('{');
  for (final field in definition.fields.values) {
    final child = _renderSelection(field.type, schema, '$indent  ');
    if (child.isEmpty) {
      inner.writeln('$indent  ${field.name}');
    } else {
      inner.writeln('$indent  ${field.name} $child');
    }
  }
  inner.write('$indent}');
  return inner.toString();
}

String _renderType(_TypeRef type) {
  final base = type.isList ? '[${_renderType(type.itemType!)}]' : type.baseName;
  return type.isNonNull ? '$base!' : base;
}

String _quoteMulti(String value) {
  final escaped = value.replaceAll(r'$', r'\$');
  return "'''\n${escaped.split('\n').map((line) => '  $line').join('\n')}\n'''";
}

class _Operation {
  _Operation(this.kind, this.fieldName, _Schema schema) {
    if (!schema.types[rootType]!.fields.containsKey(fieldName)) {
      throw StateError('Missing $rootType field $fieldName in GraphQL schema');
    }
  }

  final String kind;
  final String fieldName;

  String get rootType => kind == 'query' ? 'Query' : 'Mutation';
}

class _Schema {
  _Schema(this.types);

  factory _Schema.parse(String source) {
    final cleaned = source
        .replaceAll(RegExp(r'"""[\s\S]*?"""'), '')
        .replaceAll(RegExp(r'#[^\n]*'), '');
    final types = <String, _TypeDefinition>{};
    final pattern = RegExp(
      r'(?:^|\n)(type|input|enum)\s+([A-Za-z_][A-Za-z0-9_]*)(?:\s+implements\s+[^{]+)?\s*\{([\s\S]*?)\n\}',
      multiLine: true,
    );
    for (final match in pattern.allMatches(cleaned)) {
      final kind = match.group(1)!;
      final name = match.group(2)!;
      final body = match.group(3)!;
      if (kind == 'enum') {
        final values = body
            .split(RegExp(r'\s+'))
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty && !value.startsWith('@'))
            .toList(growable: false);
        types[name] = _EnumDefinition(name, values);
      } else if (kind == 'input') {
        types[name] = _InputDefinition(name, _parseFields(body));
      } else {
        types[name] = _ObjectDefinition(name, _parseFields(body));
      }
    }
    return _Schema(types);
  }

  final Map<String, _TypeDefinition> types;
}

abstract class _TypeDefinition {
  _TypeDefinition(this.name);
  final String name;
  Map<String, _FieldDefinition> get fields;
}

class _ObjectDefinition extends _TypeDefinition {
  _ObjectDefinition(super.name, this.fields);
  @override
  final Map<String, _FieldDefinition> fields;
}

class _InputDefinition extends _TypeDefinition {
  _InputDefinition(super.name, this.fields);
  @override
  final Map<String, _FieldDefinition> fields;
}

class _EnumDefinition extends _TypeDefinition {
  _EnumDefinition(super.name, this.values);
  final List<String> values;
  @override
  Map<String, _FieldDefinition> get fields => const {};
}

class _FieldDefinition {
  _FieldDefinition(this.name, this.type, this.args);
  final String name;
  final _TypeRef type;
  final Map<String, _FieldDefinition> args;
}

class _TypeRef {
  _TypeRef(
    this.baseName, {
    this.isList = false,
    this.isNonNull = false,
    this.itemType,
  });
  final String baseName;
  final bool isList;
  final bool isNonNull;
  final _TypeRef? itemType;

  Iterable<String> get referencedNames sync* {
    if (isList) {
      yield* itemType!.referencedNames;
    } else {
      yield baseName;
    }
  }
}

Map<String, _FieldDefinition> _parseFields(String body) {
  final parser = _BlockParser(body);
  final result = <String, _FieldDefinition>{};
  while (!parser.atEnd) {
    parser.skipWhitespace();
    if (parser.atEnd) break;
    final name = parser.readIdentifier();
    if (name.isEmpty) break;
    Map<String, _FieldDefinition> args = const {};
    parser.skipWhitespace();
    if (parser.peek == '(') {
      args = _parseArgs(parser);
    }
    parser.skipWhitespace();
    if (parser.peek != ':') {
      throw StateError('Expected ":" after GraphQL field "$name"');
    }
    parser.advance();
    final type = _parseType(parser);
    result[name] = _FieldDefinition(name, type, args);
    parser.skipToNextLine();
  }
  return result;
}

Map<String, _FieldDefinition> _parseArgs(_BlockParser parser) {
  parser.advance();
  final args = <String, _FieldDefinition>{};
  while (!parser.atEnd) {
    parser.skipWhitespace();
    if (parser.peek == ')') {
      parser.advance();
      break;
    }
    final name = parser.readIdentifier();
    if (name.isEmpty) break;
    parser.skipWhitespace();
    if (parser.peek != ':') {
      throw StateError('Expected ":" after GraphQL argument "$name"');
    }
    parser.advance();
    final type = _parseType(parser);
    args[name] = _FieldDefinition(name, type, const {});
    parser.skipWhitespace();
    if (parser.peek == '=') {
      parser.skipToNextLineOrComma();
    }
  }
  return args;
}

_TypeRef _parseType(_BlockParser parser) {
  parser.skipInlineWhitespace();
  var isList = false;
  _TypeRef? itemType;
  final String base;
  if (parser.peek == '[') {
    isList = true;
    parser.advance();
    itemType = _parseType(parser);
    parser.skipInlineWhitespace();
    if (parser.peek == ']') parser.advance();
    base = itemType.baseName;
  } else {
    base = parser.readTypeIdentifier();
  }
  parser.skipInlineWhitespace();
  var nonNull = false;
  if (parser.peek == '!') {
    nonNull = true;
    parser.advance();
  }
  return _TypeRef(base, isList: isList, isNonNull: nonNull, itemType: itemType);
}

class _BlockParser {
  _BlockParser(this.source);
  final String source;
  int index = 0;

  bool get atEnd => index >= source.length;
  String? get peek => atEnd ? null : source[index];

  void advance() => index += 1;

  void skipWhitespace() {
    while (!atEnd &&
        (source[index] == ' ' ||
            source[index] == '\t' ||
            source[index] == '\n' ||
            source[index] == '\r' ||
            source[index] == ',')) {
      index += 1;
    }
  }

  void skipInlineWhitespace() {
    while (!atEnd && (source[index] == ' ' || source[index] == '\t')) {
      index += 1;
    }
  }

  String readIdentifier() {
    final start = index;
    while (!atEnd && RegExp(r'[A-Za-z0-9_]').hasMatch(source[index])) {
      index += 1;
    }
    return source.substring(start, index);
  }

  String readTypeIdentifier() => readIdentifier();

  void skipToNextLine() {
    while (!atEnd && source[index] != '\n') {
      index += 1;
    }
  }

  void skipToNextLineOrComma() {
    while (!atEnd && source[index] != '\n' && source[index] != ',') {
      index += 1;
    }
  }
}
