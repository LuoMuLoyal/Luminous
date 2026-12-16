//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_model_provider_request_models_capabilities.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateModelProviderRequestModelsCapabilities {
  /// Returns a new [CreateModelProviderRequestModelsCapabilities] instance.
  CreateModelProviderRequestModelsCapabilities({
    required this.input,

    required this.toolUse,

    required this.structuredOutput,
  });

  @JsonKey(name: r'input', required: true, includeIfNull: false)
  final List<CreateModelProviderRequestModelsCapabilitiesInputEnum> input;

  @JsonKey(name: r'toolUse', required: true, includeIfNull: false)
  final bool toolUse;

  @JsonKey(
    name: r'structuredOutput',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        CreateModelProviderRequestModelsCapabilitiesStructuredOutputEnum
            .unknownDefaultOpenApi,
  )
  final CreateModelProviderRequestModelsCapabilitiesStructuredOutputEnum
  structuredOutput;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateModelProviderRequestModelsCapabilities &&
          other.input == input &&
          other.toolUse == toolUse &&
          other.structuredOutput == structuredOutput;

  @override
  int get hashCode =>
      input.hashCode + toolUse.hashCode + structuredOutput.hashCode;

  factory CreateModelProviderRequestModelsCapabilities.fromJson(
    Map<String, dynamic> json,
  ) => _$CreateModelProviderRequestModelsCapabilitiesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$CreateModelProviderRequestModelsCapabilitiesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateModelProviderRequestModelsCapabilitiesInputEnum {
  @JsonValue(r'text')
  text(r'text'),
  @JsonValue(r'image')
  image(r'image'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateModelProviderRequestModelsCapabilitiesInputEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CreateModelProviderRequestModelsCapabilitiesStructuredOutputEnum {
  @JsonValue(r'native')
  native_(r'native'),
  @JsonValue(r'tools')
  tools(r'tools'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateModelProviderRequestModelsCapabilitiesStructuredOutputEnum(
    this.value,
  );

  final String value;

  @override
  String toString() => value;
}
