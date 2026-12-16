//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_mem0.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesMem0 {
  /// Returns a new [AdminDependenciesMem0] instance.
  AdminDependenciesMem0({
    required this.enabled,

    required this.status,

    required this.operatorMessage,

    required this.userMessage,

    required this.enableHint,
  });

  /// Whether the sidecar env toggle is on.
  @JsonKey(name: r'enabled', required: true, includeIfNull: false)
  final bool enabled;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminDependenciesMem0StatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesMem0StatusEnum status;

  @JsonKey(name: r'operatorMessage', required: true, includeIfNull: false)
  final String operatorMessage;

  @JsonKey(name: r'userMessage', required: true, includeIfNull: true)
  final String? userMessage;

  @JsonKey(name: r'enableHint', required: true, includeIfNull: true)
  final String? enableHint;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesMem0 &&
          other.enabled == enabled &&
          other.status == status &&
          other.operatorMessage == operatorMessage &&
          other.userMessage == userMessage &&
          other.enableHint == enableHint;

  @override
  int get hashCode =>
      enabled.hashCode +
      status.hashCode +
      operatorMessage.hashCode +
      (userMessage == null ? 0 : userMessage.hashCode) +
      (enableHint == null ? 0 : enableHint.hashCode);

  factory AdminDependenciesMem0.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesMem0FromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesMem0ToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesMem0StatusEnum {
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

  const AdminDependenciesMem0StatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
