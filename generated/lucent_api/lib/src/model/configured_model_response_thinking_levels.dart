//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_response_thinking_levels.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelResponseThinkingLevels {
  /// Returns a new [ConfiguredModelResponseThinkingLevels] instance.
  ConfiguredModelResponseThinkingLevels({
    required this.effort,

    required this.wire,
  });

  @JsonKey(
    name: r'effort',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConfiguredModelResponseThinkingLevelsEffortEnum.unknownDefaultOpenApi,
  )
  final ConfiguredModelResponseThinkingLevelsEffortEnum effort;

  @JsonKey(name: r'wire', required: true, includeIfNull: true)
  final String? wire;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelResponseThinkingLevels &&
          other.effort == effort &&
          other.wire == wire;

  @override
  int get hashCode => effort.hashCode + (wire == null ? 0 : wire.hashCode);

  factory ConfiguredModelResponseThinkingLevels.fromJson(
    Map<String, dynamic> json,
  ) => _$ConfiguredModelResponseThinkingLevelsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConfiguredModelResponseThinkingLevelsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConfiguredModelResponseThinkingLevelsEffortEnum {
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

  const ConfiguredModelResponseThinkingLevelsEffortEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
