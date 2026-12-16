//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_dependencies_health_details_value.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDependenciesHealthDetailsValue {
  /// Returns a new [AdminDependenciesHealthDetailsValue] instance.
  AdminDependenciesHealthDetailsValue({
    required this.status,

    this.message,

    this.durationMs,
  });

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AdminDependenciesHealthDetailsValueStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDependenciesHealthDetailsValueStatusEnum status;

  @JsonKey(name: r'message', required: false, includeIfNull: false)
  final String? message;

  @JsonKey(name: r'durationMs', required: false, includeIfNull: false)
  final num? durationMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDependenciesHealthDetailsValue &&
          other.status == status &&
          other.message == message &&
          other.durationMs == durationMs;

  @override
  int get hashCode => status.hashCode + message.hashCode + durationMs.hashCode;

  factory AdminDependenciesHealthDetailsValue.fromJson(
    Map<String, dynamic> json,
  ) => _$AdminDependenciesHealthDetailsValueFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AdminDependenciesHealthDetailsValueToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDependenciesHealthDetailsValueStatusEnum {
  @JsonValue(r'up')
  up(r'up'),
  @JsonValue(r'degraded')
  degraded(r'degraded'),
  @JsonValue(r'down')
  down(r'down'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDependenciesHealthDetailsValueStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
