//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/daily_record_trends_response_aggregates_points.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'daily_record_trends_response_aggregates.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DailyRecordTrendsResponseAggregates {
  /// Returns a new [DailyRecordTrendsResponseAggregates] instance.
  DailyRecordTrendsResponseAggregates({
    required this.kind,

    required this.points,

    required this.recordedDays,

    required this.mean,

    required this.previousMean,

    required this.delta,
  });

  /// Daily record kind in the canonical trend order.
  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        DailyRecordTrendsResponseAggregatesKindEnum.unknownDefaultOpenApi,
  )
  final DailyRecordTrendsResponseAggregatesKindEnum kind;

  /// One point for every day of the current window, in order.
  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final List<DailyRecordTrendsResponseAggregatesPoints> points;

  /// Number of days with at least one record of this kind.
  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'recordedDays', required: true, includeIfNull: false)
  final int recordedDays;

  /// Mean over recorded days with a numeric value.
  @JsonKey(name: r'mean', required: true, includeIfNull: true)
  final num? mean;

  /// Mean over the previous window, using the same rule.
  @JsonKey(name: r'previousMean', required: true, includeIfNull: true)
  final num? previousMean;

  /// mean minus previousMean when both windows have a valued day.
  @JsonKey(name: r'delta', required: true, includeIfNull: true)
  final num? delta;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyRecordTrendsResponseAggregates &&
          other.kind == kind &&
          other.points == points &&
          other.recordedDays == recordedDays &&
          other.mean == mean &&
          other.previousMean == previousMean &&
          other.delta == delta;

  @override
  int get hashCode =>
      kind.hashCode +
      points.hashCode +
      recordedDays.hashCode +
      (mean == null ? 0 : mean.hashCode) +
      (previousMean == null ? 0 : previousMean.hashCode) +
      (delta == null ? 0 : delta.hashCode);

  factory DailyRecordTrendsResponseAggregates.fromJson(
    Map<String, dynamic> json,
  ) => _$DailyRecordTrendsResponseAggregatesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$DailyRecordTrendsResponseAggregatesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Daily record kind in the canonical trend order.
enum DailyRecordTrendsResponseAggregatesKindEnum {
  @JsonValue(r'water')
  water(r'water'),
  @JsonValue(r'meal')
  meal(r'meal'),
  @JsonValue(r'vital')
  vital(r'vital'),
  @JsonValue(r'mood')
  mood(r'mood'),
  @JsonValue(r'symptom')
  symptom(r'symptom'),
  @JsonValue(r'activity')
  activity(r'activity'),
  @JsonValue(r'note')
  note(r'note'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DailyRecordTrendsResponseAggregatesKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
