//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_cycle_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateCycleRequest {
  /// Returns a new [UpdateCycleRequest] instance.
  UpdateCycleRequest({
    this.date,

    this.type,

    this.flow,

    this.symptoms,

    this.predicted,

    this.uncertain,
  });

  @JsonKey(name: r'date', required: false, includeIfNull: false)
  final String? date;

  @JsonKey(
    name: r'type',
    required: false,
    includeIfNull: false,
    unknownEnumValue: UpdateCycleRequestTypeEnum.unknownDefaultOpenApi,
  )
  final UpdateCycleRequestTypeEnum? type;

  @JsonKey(
    name: r'flow',
    required: false,
    includeIfNull: false,
    unknownEnumValue: UpdateCycleRequestFlowEnum.unknownDefaultOpenApi,
  )
  final UpdateCycleRequestFlowEnum? flow;

  @JsonKey(name: r'symptoms', required: false, includeIfNull: false)
  final List<String>? symptoms;

  @JsonKey(name: r'predicted', required: false, includeIfNull: false)
  final bool? predicted;

  @JsonKey(name: r'uncertain', required: false, includeIfNull: false)
  final bool? uncertain;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateCycleRequest &&
          other.date == date &&
          other.type == type &&
          other.flow == flow &&
          other.symptoms == symptoms &&
          other.predicted == predicted &&
          other.uncertain == uncertain;

  @override
  int get hashCode =>
      date.hashCode +
      type.hashCode +
      (flow == null ? 0 : flow.hashCode) +
      symptoms.hashCode +
      predicted.hashCode +
      uncertain.hashCode;

  factory UpdateCycleRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateCycleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateCycleRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateCycleRequestTypeEnum {
  @JsonValue(r'period')
  period(r'period'),
  @JsonValue(r'symptoms')
  symptoms(r'symptoms'),
  @JsonValue(r'intimacy')
  intimacy(r'intimacy'),
  @JsonValue(r'fertile')
  fertile(r'fertile'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UpdateCycleRequestTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum UpdateCycleRequestFlowEnum {
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'light')
  light(r'light'),
  @JsonValue(r'medium')
  medium(r'medium'),
  @JsonValue(r'heavy')
  heavy(r'heavy'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const UpdateCycleRequestFlowEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
