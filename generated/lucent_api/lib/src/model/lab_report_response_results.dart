//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_report_response_results.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabReportResponseResults {
  /// Returns a new [LabReportResponseResults] instance.
  LabReportResponseResults({
    required this.id,

    required this.name,

    required this.value,

    required this.text,

    required this.unit,

    required this.low,

    required this.high,

    required this.rangeText,

    required this.flag,

    required this.position,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'value', required: true, includeIfNull: true)
  final num? value;

  @JsonKey(name: r'text', required: true, includeIfNull: true)
  final String? text;

  @JsonKey(name: r'unit', required: true, includeIfNull: true)
  final String? unit;

  @JsonKey(name: r'low', required: true, includeIfNull: true)
  final num? low;

  @JsonKey(name: r'high', required: true, includeIfNull: true)
  final num? high;

  @JsonKey(name: r'rangeText', required: true, includeIfNull: true)
  final String? rangeText;

  @JsonKey(
    name: r'flag',
    required: true,
    includeIfNull: false,
    unknownEnumValue: LabReportResponseResultsFlagEnum.unknownDefaultOpenApi,
  )
  final LabReportResponseResultsFlagEnum flag;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'position', required: true, includeIfNull: false)
  final int position;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabReportResponseResults &&
          other.id == id &&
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
      id.hashCode +
      name.hashCode +
      (value == null ? 0 : value.hashCode) +
      (text == null ? 0 : text.hashCode) +
      (unit == null ? 0 : unit.hashCode) +
      (low == null ? 0 : low.hashCode) +
      (high == null ? 0 : high.hashCode) +
      (rangeText == null ? 0 : rangeText.hashCode) +
      flag.hashCode +
      position.hashCode;

  factory LabReportResponseResults.fromJson(Map<String, dynamic> json) =>
      _$LabReportResponseResultsFromJson(json);

  Map<String, dynamic> toJson() => _$LabReportResponseResultsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LabReportResponseResultsFlagEnum {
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

  const LabReportResponseResultsFlagEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
