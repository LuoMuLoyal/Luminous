//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'put_model_selection_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PutModelSelectionRequest {
  /// Returns a new [PutModelSelectionRequest] instance.
  PutModelSelectionRequest({
    required this.modelId,

    required this.reasoningEffort,
  });

  @JsonKey(name: r'modelId', required: true, includeIfNull: true)
  final String? modelId;

  @JsonKey(
    name: r'reasoningEffort',
    required: true,
    includeIfNull: true,
    unknownEnumValue:
        PutModelSelectionRequestReasoningEffortEnum.unknownDefaultOpenApi,
  )
  final PutModelSelectionRequestReasoningEffortEnum? reasoningEffort;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PutModelSelectionRequest &&
          other.modelId == modelId &&
          other.reasoningEffort == reasoningEffort;

  @override
  int get hashCode =>
      (modelId == null ? 0 : modelId.hashCode) +
      (reasoningEffort == null ? 0 : reasoningEffort.hashCode);

  factory PutModelSelectionRequest.fromJson(Map<String, dynamic> json) =>
      _$PutModelSelectionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PutModelSelectionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PutModelSelectionRequestReasoningEffortEnum {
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

  const PutModelSelectionRequestReasoningEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
