//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_events_check_ins.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseEventsCheckIns {
  /// Returns a new [UserDataExportResponseEventsCheckIns] instance.
  UserDataExportResponseEventsCheckIns({
    required this.id,

    required this.date,

    required this.outcome,

    required this.createdAt,

    required this.updatedAt,
  });

  /// Check-in id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Calendar day (YYYY-MM-DD).
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Outcome reported that day.
  @JsonKey(name: r'outcome', required: true, includeIfNull: false)
  final String outcome;

  /// Creation time (ISO 8601).
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Update time (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseEventsCheckIns &&
          other.id == id &&
          other.date == date &&
          other.outcome == outcome &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      date.hashCode +
      outcome.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory UserDataExportResponseEventsCheckIns.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseEventsCheckInsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseEventsCheckInsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
