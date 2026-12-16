//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_list_response_items_capabilities.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelListResponseItemsCapabilities {
  /// Returns a new [ConfiguredModelListResponseItemsCapabilities] instance.
  ConfiguredModelListResponseItemsCapabilities({
    required this.input,

    required this.toolUse,

    required this.structuredOutput,
  });

  @JsonKey(name: r'input', required: true, includeIfNull: false)
  final List<ConfiguredModelListResponseItemsCapabilitiesInputEnum> input;

  @JsonKey(name: r'toolUse', required: true, includeIfNull: false)
  final bool toolUse;

  @JsonKey(
    name: r'structuredOutput',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ConfiguredModelListResponseItemsCapabilitiesStructuredOutputEnum
            .unknownDefaultOpenApi,
  )
  final ConfiguredModelListResponseItemsCapabilitiesStructuredOutputEnum
  structuredOutput;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelListResponseItemsCapabilities &&
          other.input == input &&
          other.toolUse == toolUse &&
          other.structuredOutput == structuredOutput;

  @override
  int get hashCode =>
      input.hashCode + toolUse.hashCode + structuredOutput.hashCode;

  factory ConfiguredModelListResponseItemsCapabilities.fromJson(
    Map<String, dynamic> json,
  ) => _$ConfiguredModelListResponseItemsCapabilitiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ConfiguredModelListResponseItemsCapabilitiesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ConfiguredModelListResponseItemsCapabilitiesInputEnum {
  @JsonValue(r'text')
  text(r'text'),
  @JsonValue(r'image')
  image(r'image'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConfiguredModelListResponseItemsCapabilitiesInputEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ConfiguredModelListResponseItemsCapabilitiesStructuredOutputEnum {
  @JsonValue(r'native')
  native_(r'native'),
  @JsonValue(r'tools')
  tools(r'tools'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ConfiguredModelListResponseItemsCapabilitiesStructuredOutputEnum(
    this.value,
  );

  final String value;

  @override
  String toString() => value;
}
