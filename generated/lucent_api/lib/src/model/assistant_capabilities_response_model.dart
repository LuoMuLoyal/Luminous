//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/assistant_capabilities_response_model_capabilities.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'assistant_capabilities_response_model.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AssistantCapabilitiesResponseModel {
  /// Returns a new [AssistantCapabilitiesResponseModel] instance.
  AssistantCapabilitiesResponseModel({
    required this.source_,

    required this.providerName,

    required this.modelId,

    required this.modelName,

    required this.reasoningEffort,

    required this.availableEfforts,

    required this.defaultEffort,

    required this.capabilities,

    required this.configVersion,

    required this.usable,

    required this.unavailableReason,
  });

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        AssistantCapabilitiesResponseModelSource_Enum.unknownDefaultOpenApi,
  )
  final AssistantCapabilitiesResponseModelSource_Enum source_;

  @JsonKey(name: r'providerName', required: true, includeIfNull: true)
  final String? providerName;

  @JsonKey(name: r'modelId', required: true, includeIfNull: true)
  final String? modelId;

  @JsonKey(name: r'modelName', required: true, includeIfNull: true)
  final String? modelName;

  @JsonKey(name: r'reasoningEffort', required: true, includeIfNull: true)
  final String? reasoningEffort;

  @JsonKey(name: r'availableEfforts', required: true, includeIfNull: false)
  final List<String> availableEfforts;

  @JsonKey(name: r'defaultEffort', required: true, includeIfNull: true)
  final String? defaultEffort;

  @JsonKey(name: r'capabilities', required: true, includeIfNull: false)
  final AssistantCapabilitiesResponseModelCapabilities capabilities;

  @JsonKey(name: r'configVersion', required: true, includeIfNull: true)
  final String? configVersion;

  @JsonKey(name: r'usable', required: true, includeIfNull: false)
  final bool usable;

  @JsonKey(name: r'unavailableReason', required: true, includeIfNull: true)
  final String? unavailableReason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssistantCapabilitiesResponseModel &&
          other.source_ == source_ &&
          other.providerName == providerName &&
          other.modelId == modelId &&
          other.modelName == modelName &&
          other.reasoningEffort == reasoningEffort &&
          other.availableEfforts == availableEfforts &&
          other.defaultEffort == defaultEffort &&
          other.capabilities == capabilities &&
          other.configVersion == configVersion &&
          other.usable == usable &&
          other.unavailableReason == unavailableReason;

  @override
  int get hashCode =>
      source_.hashCode +
      (providerName == null ? 0 : providerName.hashCode) +
      (modelId == null ? 0 : modelId.hashCode) +
      (modelName == null ? 0 : modelName.hashCode) +
      (reasoningEffort == null ? 0 : reasoningEffort.hashCode) +
      availableEfforts.hashCode +
      (defaultEffort == null ? 0 : defaultEffort.hashCode) +
      capabilities.hashCode +
      (configVersion == null ? 0 : configVersion.hashCode) +
      usable.hashCode +
      (unavailableReason == null ? 0 : unavailableReason.hashCode);

  factory AssistantCapabilitiesResponseModel.fromJson(
    Map<String, dynamic> json,
  ) => _$AssistantCapabilitiesResponseModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$AssistantCapabilitiesResponseModelToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AssistantCapabilitiesResponseModelSource_Enum {
  @JsonValue(r'operator')
  operator_(r'operator'),
  @JsonValue(r'user')
  user(r'user'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AssistantCapabilitiesResponseModelSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
