//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'configured_model_test_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ConfiguredModelTestResponse {
  /// Returns a new [ConfiguredModelTestResponse] instance.
  ConfiguredModelTestResponse({
    required this.ok,

    required this.classification,

    required this.latencyMs,

    required this.providerName,

    required this.modelId,

    required this.modelName,
  });

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @JsonKey(name: r'classification', required: true, includeIfNull: false)
  final String classification;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'latencyMs', required: true, includeIfNull: false)
  final int latencyMs;

  @JsonKey(name: r'providerName', required: true, includeIfNull: true)
  final String? providerName;

  @JsonKey(name: r'modelId', required: true, includeIfNull: true)
  final String? modelId;

  @JsonKey(name: r'modelName', required: true, includeIfNull: true)
  final String? modelName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfiguredModelTestResponse &&
          other.ok == ok &&
          other.classification == classification &&
          other.latencyMs == latencyMs &&
          other.providerName == providerName &&
          other.modelId == modelId &&
          other.modelName == modelName;

  @override
  int get hashCode =>
      ok.hashCode +
      classification.hashCode +
      latencyMs.hashCode +
      (providerName == null ? 0 : providerName.hashCode) +
      (modelId == null ? 0 : modelId.hashCode) +
      (modelName == null ? 0 : modelName.hashCode);

  factory ConfiguredModelTestResponse.fromJson(Map<String, dynamic> json) =>
      _$ConfiguredModelTestResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ConfiguredModelTestResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
