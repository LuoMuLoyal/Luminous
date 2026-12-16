//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_semantica.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesSemantica {
  /// Returns a new [AdminDependenciesSemantica] instance.
  AdminDependenciesSemantica({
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
    unknownEnumValue:
        AdminDependenciesSemanticaStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesSemanticaStatusEnum status;

  @JsonKey(name: r'operatorMessage', required: true, includeIfNull: false)
  final String operatorMessage;

  @JsonKey(name: r'userMessage', required: true, includeIfNull: true)
  final String? userMessage;

  @JsonKey(name: r'enableHint', required: true, includeIfNull: true)
  final String? enableHint;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesSemantica &&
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

  factory AdminDependenciesSemantica.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesSemanticaFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesSemanticaToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesSemanticaStatusEnum {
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

  const AdminDependenciesSemanticaStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
