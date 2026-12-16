//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_response_capabilities.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelResponseCapabilities {
  /// Returns a new [ConfiguredModelResponseCapabilities] instance.
  ConfiguredModelResponseCapabilities({
    required this.input,

    required this.toolUse,

    required this.structuredOutput,
  });

  @JsonKey(name: r'input', required: true, includeIfNull: false)
  final List<ConfiguredModelResponseCapabilitiesInputEnum> input;

  @JsonKey(name: r'toolUse', required: true, includeIfNull: false)
  final bool toolUse;

  @JsonKey(
    name: r'structuredOutput',
    required: true,
    includeIfNull: false,
    unknownEnumValue: ConfiguredModelResponseCapabilitiesStructuredOutputEnum
        .unknownDefaultOpenApi,
  )
  final ConfiguredModelResponseCapabilitiesStructuredOutputEnum
  structuredOutput;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelResponseCapabilities &&
          other.input == input &&
          other.toolUse == toolUse &&
          other.structuredOutput == structuredOutput;

  @override
  int get hashCode =>
      input.hashCode + toolUse.hashCode + structuredOutput.hashCode;

  factory ConfiguredModelResponseCapabilities.fromJson(
    Map<String, dynamic> json,
  ) => _$ConfiguredModelResponseCapabilitiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConfiguredModelResponseCapabilitiesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConfiguredModelResponseCapabilitiesInputEnum {
  @JsonValue(r'text')
  text(r'text'),
  @JsonValue(r'image')
  image(r'image'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConfiguredModelResponseCapabilitiesInputEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConfiguredModelResponseCapabilitiesStructuredOutputEnum {
  @JsonValue(r'native')
  native_(r'native'),
  @JsonValue(r'tools')
  tools(r'tools'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConfiguredModelResponseCapabilitiesStructuredOutputEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
