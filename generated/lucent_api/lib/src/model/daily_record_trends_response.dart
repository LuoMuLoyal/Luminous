//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/daily_record_trends_response_aggregates.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'daily_record_trends_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DailyRecordTrendsResponse {
  /// Returns a new [DailyRecordTrendsResponse] instance.
  DailyRecordTrendsResponse({
    required this.period,

    required this.windowStart,

    required this.windowEnd,

    required this.previousWindowStart,

    required this.previousWindowEnd,

    required this.aggregates,
  });

  /// Trailing window length that was aggregated.
  @JsonKey(
    name: r'period',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DailyRecordTrendsResponsePeriodEnum.unknownDefaultOpenApi,
  )
  final DailyRecordTrendsResponsePeriodEnum period;

  /// First day of the current window (YYYY-MM-DD).
  @JsonKey(name: r'windowStart', required: true, includeIfNull: false)
  final String windowStart;

  /// Anchor day / last day of the current window (YYYY-MM-DD).
  @JsonKey(name: r'windowEnd', required: true, includeIfNull: false)
  final String windowEnd;

  /// First day of the equal-length previous window (YYYY-MM-DD).
  @JsonKey(name: r'previousWindowStart', required: true, includeIfNull: false)
  final String previousWindowStart;

  /// Last day of the equal-length previous window (YYYY-MM-DD).
  @JsonKey(name: r'previousWindowEnd', required: true, includeIfNull: false)
  final String previousWindowEnd;

  /// Aggregates for the eight daily record kinds.
  @JsonKey(name: r'aggregates', required: true, includeIfNull: false)
  final List<DailyRecordTrendsResponseAggregates> aggregates;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyRecordTrendsResponse &&
          other.period == period &&
          other.windowStart == windowStart &&
          other.windowEnd == windowEnd &&
          other.previousWindowStart == previousWindowStart &&
          other.previousWindowEnd == previousWindowEnd &&
          other.aggregates == aggregates;

  @override
  int get hashCode =>
      period.hashCode +
      windowStart.hashCode +
      windowEnd.hashCode +
      previousWindowStart.hashCode +
      previousWindowEnd.hashCode +
      aggregates.hashCode;

  factory DailyRecordTrendsResponse.fromJson(Map<String, dynamic> json) =>
      _$DailyRecordTrendsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DailyRecordTrendsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Trailing window length that was aggregated.
enum DailyRecordTrendsResponsePeriodEnum {
  @JsonValue(r'week')
  week(r'week'),
  @JsonValue(r'month')
  month(r'month'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DailyRecordTrendsResponsePeriodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
