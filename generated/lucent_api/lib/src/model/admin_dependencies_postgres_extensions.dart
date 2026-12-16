//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_dependencies_postgres_extensions_extensions.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_postgres_extensions.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesPostgresExtensions {
  /// Returns a new [AdminDependenciesPostgresExtensions] instance.
  AdminDependenciesPostgresExtensions({
    required this.status,

    required this.operatorMessage,

    required this.userMessage,

    required this.enableHint,

    required this.extensions,
  });

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminDependenciesPostgresExtensionsStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesPostgresExtensionsStatusEnum status;

  @JsonKey(name: r'operatorMessage', required: true, includeIfNull: false)
  final String operatorMessage;

  @JsonKey(name: r'userMessage', required: true, includeIfNull: true)
  final String? userMessage;

  @JsonKey(name: r'enableHint', required: true, includeIfNull: true)
  final String? enableHint;

  @JsonKey(name: r'extensions', required: true, includeIfNull: false)
  final List<AdminDependenciesPostgresExtensionsExtensions> extensions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesPostgresExtensions &&
          other.status == status &&
          other.operatorMessage == operatorMessage &&
          other.userMessage == userMessage &&
          other.enableHint == enableHint &&
          other.extensions == extensions;

  @override
  int get hashCode =>
      status.hashCode +
      operatorMessage.hashCode +
      (userMessage == null ? 0 : userMessage.hashCode) +
      (enableHint == null ? 0 : enableHint.hashCode) +
      extensions.hashCode;

  factory AdminDependenciesPostgresExtensions.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminDependenciesPostgresExtensionsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminDependenciesPostgresExtensionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesPostgresExtensionsStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'inactive')
  inactive(r'inactive'),
  @JsonValue(r'degraded')
  degraded(r'degraded'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesPostgresExtensionsStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
