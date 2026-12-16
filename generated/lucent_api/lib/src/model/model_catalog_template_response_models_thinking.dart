//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/model_catalog_template_response_models_thinking_levels.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_catalog_template_response_models_thinking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelCatalogTemplateResponseModelsThinking {
  /// Returns a new [ModelCatalogTemplateResponseModelsThinking] instance.
  ModelCatalogTemplateResponseModelsThinking({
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
    unknownEnumValue:
        ModelCatalogTemplateResponseModelsThinkingDefaultEffortEnum
            .unknownDefaultOpenApi,
  )
  final ModelCatalogTemplateResponseModelsThinkingDefaultEffortEnum?
  defaultEffort;

  @JsonKey(name: r'levels', required: true, includeIfNull: false)
  final List<ModelCatalogTemplateResponseModelsThinkingLevels> levels;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelCatalogTemplateResponseModelsThinking &&
          other.supported == supported &&
          other.defaultEffort == defaultEffort &&
          other.levels == levels;

  @override
  int get hashCode =>
      supported.hashCode +
      (defaultEffort == null ? 0 : defaultEffort.hashCode) +
      levels.hashCode;

  factory ModelCatalogTemplateResponseModelsThinking.fromJson(
    Map<String, dynamic> json,
  ) => _$ModelCatalogTemplateResponseModelsThinkingFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ModelCatalogTemplateResponseModelsThinkingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelCatalogTemplateResponseModelsThinkingDefaultEffortEnum {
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

  const ModelCatalogTemplateResponseModelsThinkingDefaultEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
