//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/create_configured_model_request_thinking_levels.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_configured_model_request_thinking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateConfiguredModelRequestThinking {
  /// Returns a new [CreateConfiguredModelRequestThinking] instance.
  CreateConfiguredModelRequestThinking({
    required this.supported,

    required this.defaultEffort,

    required this.levels,
  });

  @JsonKey(name: r'supported', required: true, includeIfNull: false)
  final bool supported;

  @JsonKey(
    name: r'defaultEffort',
    required: true,
    includeIfNull: true,
    unknownEnumValue: CreateConfiguredModelRequestThinkingDefaultEffortEnum
        .unknownDefaultOpenApi,
  )
  final CreateConfiguredModelRequestThinkingDefaultEffortEnum? defaultEffort;

  @JsonKey(name: r'levels', required: true, includeIfNull: false)
  final List<CreateConfiguredModelRequestThinkingLevels> levels;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateConfiguredModelRequestThinking &&
          other.supported == supported &&
          other.defaultEffort == defaultEffort &&
          other.levels == levels;

  @override
  int get hashCode =>
      supported.hashCode +
      (defaultEffort == null ? 0 : defaultEffort.hashCode) +
      levels.hashCode;

  factory CreateConfiguredModelRequestThinking.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateConfiguredModelRequestThinkingFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateConfiguredModelRequestThinkingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateConfiguredModelRequestThinkingDefaultEffortEnum {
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

  const CreateConfiguredModelRequestThinkingDefaultEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
