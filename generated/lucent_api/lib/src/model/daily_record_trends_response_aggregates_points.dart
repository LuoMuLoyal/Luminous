//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'daily_record_trends_response_aggregates_points.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DailyRecordTrendsResponseAggregatesPoints {
  /// Returns a new [DailyRecordTrendsResponseAggregatesPoints] instance.
  DailyRecordTrendsResponseAggregatesPoints({
    required this.date,

    required this.recorded,

    required this.value,
  });

  /// Calendar day in YYYY-MM-DD format.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Whether at least one record of this kind exists on the day.
  @JsonKey(name: r'recorded', required: true, includeIfNull: false)
  final bool recorded;

  /// Aggregated numeric value for the day; null for unrecorded days and for recorded days without a comparable value.
  @JsonKey(name: r'value', required: true, includeIfNull: true)
  final num? value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyRecordTrendsResponseAggregatesPoints &&
          other.date == date &&
          other.recorded == recorded &&
          other.value == value;

  @override
  int get hashCode =>
      date.hashCode + recorded.hashCode + (value == null ? 0 : value.hashCode);

  factory DailyRecordTrendsResponseAggregatesPoints.fromJson(
    Map<String, dynamic> json,
  ) => _$DailyRecordTrendsResponseAggregatesPointsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DailyRecordTrendsResponseAggregatesPointsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
