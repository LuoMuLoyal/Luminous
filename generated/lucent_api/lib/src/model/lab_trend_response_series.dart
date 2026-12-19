//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/lab_trend_response_series_points.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lab_trend_response_series.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LabTrendResponseSeries {
  /// Returns a new [LabTrendResponseSeries] instance.
  LabTrendResponseSeries({
    required this.name,

    required this.unit,

    required this.points,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'unit', required: true, includeIfNull: true)
  final String? unit;

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<LabTrendResponseSeriesPoints> points;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabTrendResponseSeries &&
          other.name == name &&
          other.unit == unit &&
          other.points == points;

  @override
  int get hashCode =>
      name.hashCode + (unit == null ? 0 : unit.hashCode) + points.hashCode;

  factory LabTrendResponseSeries.fromJson(Map<String, dynamic> json) =>
      _$LabTrendResponseSeriesFromJson(json);

  Map<String, dynamic> toJson() => _$LabTrendResponseSeriesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
