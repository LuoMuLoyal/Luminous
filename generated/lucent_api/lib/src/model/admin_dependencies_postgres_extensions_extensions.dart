//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_postgres_extensions_extensions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesPostgresExtensionsExtensions {
  /// Returns a new [AdminDependenciesPostgresExtensionsExtensions] instance.
  AdminDependenciesPostgresExtensionsExtensions({
    required this.name,

    required this.present,

    required this.role,
  });

  @JsonKey(
    name: r'name',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminDependenciesPostgresExtensionsExtensionsNameEnum
        .unknownDefaultOpenApi,
  )
  final AdminDependenciesPostgresExtensionsExtensionsNameEnum name;

  @JsonKey(name: r'present', required: true, includeIfNull: false)
  final bool present;

  @JsonKey(name: r'role', required: true, includeIfNull: false)
  final String role;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesPostgresExtensionsExtensions &&
          other.name == name &&
          other.present == present &&
          other.role == role;

  @override
  int get hashCode => name.hashCode + present.hashCode + role.hashCode;

  factory AdminDependenciesPostgresExtensionsExtensions.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminDependenciesPostgresExtensionsExtensionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminDependenciesPostgresExtensionsExtensionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesPostgresExtensionsExtensionsNameEnum {
  @JsonValue(r'vector')
  vector(r'vector'),
  @JsonValue(r'pg_trgm')
  pgTrgm(r'pg_trgm'),
  @JsonValue(r'zhparser')
  zhparser(r'zhparser'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesPostgresExtensionsExtensionsNameEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
