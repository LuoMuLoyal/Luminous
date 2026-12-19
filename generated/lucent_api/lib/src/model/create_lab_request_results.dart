//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_lab_request_results.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateLabRequestResults {
  /// Returns a new [CreateLabRequestResults] instance.
  CreateLabRequestResults({
    required this.name,

    this.value,

    this.text,

    this.unit,

    this.low,

    this.high,

    this.rangeText,

    this.flag,

    this.position,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  // minimum: -1000000000
  // maximum: 1000000000
  @JsonKey(name: r'value', required: false, includeIfNull: false)
  final num? value;

  @JsonKey(name: r'text', required: false, includeIfNull: false)
  final String? text;

  @JsonKey(name: r'unit', required: false, includeIfNull: false)
  final String? unit;

  // minimum: -1000000000
  // maximum: 1000000000
  @JsonKey(name: r'low', required: false, includeIfNull: false)
  final num? low;

  // minimum: -1000000000
  // maximum: 1000000000
  @JsonKey(name: r'high', required: false, includeIfNull: false)
  final num? high;

  @JsonKey(name: r'rangeText', required: false, includeIfNull: false)
  final String? rangeText;

  @JsonKey(
    name: r'flag',
    required: false,
    includeIfNull: false,
    unknownEnumValue: CreateLabRequestResultsFlagEnum.unknownDefaultOpenApi,
  )
  final CreateLabRequestResultsFlagEnum? flag;

  // minimum: 0
  // maximum: 1000
  @JsonKey(name: r'position', required: false, includeIfNull: false)
  final int? position;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateLabRequestResults &&
          other.name == name &&
          other.value == value &&
          other.text == text &&
          other.unit == unit &&
          other.low == low &&
          other.high == high &&
          other.rangeText == rangeText &&
          other.flag == flag &&
          other.position == position;

  @override
  int get hashCode =>
      name.hashCode +
      (value == null ? 0 : value.hashCode) +
      (text == null ? 0 : text.hashCode) +
      (unit == null ? 0 : unit.hashCode) +
      (low == null ? 0 : low.hashCode) +
      (high == null ? 0 : high.hashCode) +
      (rangeText == null ? 0 : rangeText.hashCode) +
      flag.hashCode +
      position.hashCode;

  factory CreateLabRequestResults.fromJson(Map<String, dynamic> json) =>
      _$CreateLabRequestResultsFromJson(json);

  Map<String, dynamic> toJson() => _$CreateLabRequestResultsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateLabRequestResultsFlagEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'normal')
  normal(r'normal'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown')
  unknown(r'unknown'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CreateLabRequestResultsFlagEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
