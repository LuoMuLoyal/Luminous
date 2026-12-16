//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'model_provider_test_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ModelProviderTestResponse {
  /// Returns a new [ModelProviderTestResponse] instance.
  ModelProviderTestResponse({
    required this.ok,

    required this.classification,

    required this.checked,

    required this.modelCount,
  });

  @JsonKey(name: r'ok', required: true, includeIfNull: false)
  final bool ok;

  @JsonKey(name: r'classification', required: true, includeIfNull: false)
  final String classification;

  @JsonKey(
    name: r'checked',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ModelProviderTestResponseCheckedEnum.unknownDefaultOpenApi,
  )
  final ModelProviderTestResponseCheckedEnum checked;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'modelCount', required: true, includeIfNull: true)
  final int? modelCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelProviderTestResponse &&
          other.ok == ok &&
          other.classification == classification &&
          other.checked == checked &&
          other.modelCount == modelCount;

  @override
  int get hashCode =>
      ok.hashCode +
      classification.hashCode +
      checked.hashCode +
      (modelCount == null ? 0 : modelCount.hashCode);

  factory ModelProviderTestResponse.fromJson(Map<String, dynamic> json) =>
      _$ModelProviderTestResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ModelProviderTestResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ModelProviderTestResponseCheckedEnum {
  @JsonValue(r'catalog')
  catalog(r'catalog'),
  @JsonValue(r'models')
  models(r'models'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ModelProviderTestResponseCheckedEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
