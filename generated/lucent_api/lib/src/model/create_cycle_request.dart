//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_cycle_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCycleRequest {
  /// Returns a new [CreateCycleRequest] instance.
  CreateCycleRequest({
    required this.date,

    required this.type,

    this.flow,

    this.symptoms,

    this.predicted,

    this.uncertain,
  });

  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CreateCycleRequestTypeEnum.unknownDefaultOpenApi,
  )
  final CreateCycleRequestTypeEnum type;

  @JsonKey(
    name: r'flow',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CreateCycleRequestFlowEnum.unknownDefaultOpenApi,
  )
  final CreateCycleRequestFlowEnum? flow;

  @JsonKey(name: r'symptoms', required: false, includeIfNull: false)
  final List<String>? symptoms;

  @JsonKey(name: r'predicted', required: false, includeIfNull: false)
  final bool? predicted;

  @JsonKey(name: r'uncertain', required: false, includeIfNull: false)
  final bool? uncertain;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateCycleRequest &&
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

  factory CreateCycleRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCycleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCycleRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateCycleRequestTypeEnum {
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

  const CreateCycleRequestTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CreateCycleRequestFlowEnum {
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

  const CreateCycleRequestFlowEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
