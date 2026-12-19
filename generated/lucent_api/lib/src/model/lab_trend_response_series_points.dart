//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_trend_response_series_points.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabTrendResponseSeriesPoints {
  /// Returns a new [LabTrendResponseSeriesPoints] instance.
  LabTrendResponseSeriesPoints({
    required this.reportId,

    required this.occurredAt,

    required this.value,

    required this.flag,

    required this.low,

    required this.high,

    required this.rangeText,

    required this.delta,

    required this.deltaPct,
  });

  @JsonKey(name: r'reportId', required: true, includeIfNull: false)
  final String reportId;

  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final String occurredAt;

  @JsonKey(name: r'value', required: true, includeIfNull: false)
  final num value;

  @JsonKey(
    name: r'flag',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        LabTrendResponseSeriesPointsFlagEnum.unknownDefaultOpenApi,
  )
  final LabTrendResponseSeriesPointsFlagEnum flag;

  @JsonKey(name: r'low', required: true, includeIfNull: true)
  final num? low;

  @JsonKey(name: r'high', required: true, includeIfNull: true)
  final num? high;

  @JsonKey(name: r'rangeText', required: true, includeIfNull: true)
  final String? rangeText;

  @JsonKey(name: r'delta', required: true, includeIfNull: true)
  final num? delta;

  @JsonKey(name: r'deltaPct', required: true, includeIfNull: true)
  final num? deltaPct;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabTrendResponseSeriesPoints &&
          other.reportId == reportId &&
          other.occurredAt == occurredAt &&
          other.value == value &&
          other.flag == flag &&
          other.low == low &&
          other.high == high &&
          other.rangeText == rangeText &&
          other.delta == delta &&
          other.deltaPct == deltaPct;

  @override
  int get hashCode =>
      reportId.hashCode +
      occurredAt.hashCode +
      value.hashCode +
      flag.hashCode +
      (low == null ? 0 : low.hashCode) +
      (high == null ? 0 : high.hashCode) +
      (rangeText == null ? 0 : rangeText.hashCode) +
      (delta == null ? 0 : delta.hashCode) +
      (deltaPct == null ? 0 : deltaPct.hashCode);

  factory LabTrendResponseSeriesPoints.fromJson(Map<String, dynamic> json) =>
      _$LabTrendResponseSeriesPointsFromJson(json);

  Map<String, dynamic> toJson() => _$LabTrendResponseSeriesPointsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LabTrendResponseSeriesPointsFlagEnum {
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

  const LabTrendResponseSeriesPointsFlagEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
