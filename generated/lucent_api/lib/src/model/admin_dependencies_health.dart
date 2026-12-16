//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/admin_dependencies_health_details_value.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_health.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesHealth {
  /// Returns a new [AdminDependenciesHealth] instance.
  AdminDependenciesHealth({required this.status, required this.details});

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminDependenciesHealthStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesHealthStatusEnum status;

  @JsonKey(name: r'details', required: true, includeIfNull: false)
  final Map<String, AdminDependenciesHealthDetailsValue> details;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesHealth &&
          other.status == status &&
          other.details == details;

  @override
  int get hashCode => status.hashCode + details.hashCode;

  factory AdminDependenciesHealth.fromJson(Map<String, dynamic> json) =>
      _$AdminDependenciesHealthFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDependenciesHealthToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesHealthStatusEnum {
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'error')
  error(r'error'),
  @JsonValue(r'degraded')
  degraded(r'degraded'),
  @JsonValue(r'shutting_down')
  shuttingDown(r'shutting_down'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesHealthStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
