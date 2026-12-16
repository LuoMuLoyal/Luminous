//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/configured_model_list_response_items_thinking_levels.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_list_response_items_thinking.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelListResponseItemsThinking {
  /// Returns a new [ConfiguredModelListResponseItemsThinking] instance.
  ConfiguredModelListResponseItemsThinking({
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
    unknownEnumValue: ConfiguredModelListResponseItemsThinkingDefaultEffortEnum
        .unknownDefaultOpenApi,
  )
  final ConfiguredModelListResponseItemsThinkingDefaultEffortEnum?
  defaultEffort;

  @JsonKey(name: r'levels', required: true, includeIfNull: false)
  final List<ConfiguredModelListResponseItemsThinkingLevels> levels;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelListResponseItemsThinking &&
          other.supported == supported &&
          other.defaultEffort == defaultEffort &&
          other.levels == levels;

  @override
  int get hashCode =>
      supported.hashCode +
      (defaultEffort == null ? 0 : defaultEffort.hashCode) +
      levels.hashCode;

  factory ConfiguredModelListResponseItemsThinking.fromJson(
    Map<String, dynamic> json,
  ) => _$ConfiguredModelListResponseItemsThinkingFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConfiguredModelListResponseItemsThinkingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConfiguredModelListResponseItemsThinkingDefaultEffortEnum {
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

  const ConfiguredModelListResponseItemsThinkingDefaultEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
