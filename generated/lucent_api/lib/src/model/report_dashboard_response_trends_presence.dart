//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_dashboard_response_trends_presence.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportDashboardResponseTrendsPresence {
  /// Returns a new [ReportDashboardResponseTrendsPresence] instance.
  ReportDashboardResponseTrendsPresence({
    required this.date,

    required this.recorded,
  });

  /// Calendar date of the day in YYYY-MM-DD format.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Whether that day has an observation backing values. False means no record; true with value 0 is a real observed zero.
  @JsonKey(name: r'recorded', required: true, includeIfNull: false)
  final bool recorded;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDashboardResponseTrendsPresence &&
          other.date == date &&
          other.recorded == recorded;

  @override
  int get hashCode => date.hashCode + recorded.hashCode;

  factory ReportDashboardResponseTrendsPresence.fromJson(
    Map<String, dynamic> json,
  ) => _$ReportDashboardResponseTrendsPresenceFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ReportDashboardResponseTrendsPresenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
