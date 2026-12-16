//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/create_model_provider_request_models_thinking_levels.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_model_provider_request_models_thinking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateModelProviderRequestModelsThinking {
  /// Returns a new [CreateModelProviderRequestModelsThinking] instance.
  CreateModelProviderRequestModelsThinking({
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
    unknownEnumValue: CreateModelProviderRequestModelsThinkingDefaultEffortEnum
        .unknownDefaultOpenApi,
  )
  final CreateModelProviderRequestModelsThinkingDefaultEffortEnum?
  defaultEffort;

  @JsonKey(name: r'levels', required: true, includeIfNull: false)
  final List<CreateModelProviderRequestModelsThinkingLevels> levels;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateModelProviderRequestModelsThinking &&
          other.supported == supported &&
          other.defaultEffort == defaultEffort &&
          other.levels == levels;

  @override
  int get hashCode =>
      supported.hashCode +
      (defaultEffort == null ? 0 : defaultEffort.hashCode) +
      levels.hashCode;

  factory CreateModelProviderRequestModelsThinking.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateModelProviderRequestModelsThinkingFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateModelProviderRequestModelsThinkingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateModelProviderRequestModelsThinkingDefaultEffortEnum {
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

  const CreateModelProviderRequestModelsThinkingDefaultEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
