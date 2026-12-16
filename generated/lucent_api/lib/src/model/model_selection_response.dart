//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_selection_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelSelectionResponse {
  /// Returns a new [ModelSelectionResponse] instance.
  ModelSelectionResponse({
    required this.modelId,

    required this.reasoningEffort,

    required this.configVersion,

    required this.updatedAt,
  });

  @JsonKey(name: r'modelId', required: true, includeIfNull: true)
  final String? modelId;

  @JsonKey(
    name: r'reasoningEffort',
    required: true,
    includeIfNull: true,
    unknownEnumValue:
        ModelSelectionResponseReasoningEffortEnum.unknownDefaultOpenApi,
  )
  final ModelSelectionResponseReasoningEffortEnum? reasoningEffort;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'configVersion', required: true, includeIfNull: true)
  final int? configVersion;

  /// ISO 8601 timestamp.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: true)
  final String? updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelSelectionResponse &&
          other.modelId == modelId &&
          other.reasoningEffort == reasoningEffort &&
          other.configVersion == configVersion &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      (modelId == null ? 0 : modelId.hashCode) +
      (reasoningEffort == null ? 0 : reasoningEffort.hashCode) +
      (configVersion == null ? 0 : configVersion.hashCode) +
      (updatedAt == null ? 0 : updatedAt.hashCode);

  factory ModelSelectionResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelSelectionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelSelectionResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelSelectionResponseReasoningEffortEnum {
  @JsonValue(r'off')
  off(r'off'),
  @JsonValue(r'minimal')
  minimal(r'minimal'),
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'medium')
  medium(r'medium'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'xhigh')
  xhigh(r'xhigh'),
  @JsonValue(r'max')
  max(r'max'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelSelectionResponseReasoningEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
