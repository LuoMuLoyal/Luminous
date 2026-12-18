//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_dose_logs.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseDoseLogs {
  /// Returns a new [UserDataExportResponseDoseLogs] instance.
  UserDataExportResponseDoseLogs({
    required this.id,

    required this.healthEventId,

    required this.currentMedicineId,

    required this.reminderId,

    required this.status,

    required this.scheduledFor,

    required this.scheduledTime,

    required this.doseText,

    required this.note,

    required this.source_,

    required this.takenAt,

    required this.createdAt,

    required this.updatedAt,
  });

  /// Dose log id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Linked health event id.
  @JsonKey(name: r'healthEventId', required: true, includeIfNull: true)
  final String? healthEventId;

  /// Linked current medicine id.
  @JsonKey(name: r'currentMedicineId', required: true, includeIfNull: true)
  final String? currentMedicineId;

  /// Linked reminder id.
  @JsonKey(name: r'reminderId', required: true, includeIfNull: true)
  final String? reminderId;

  /// Dose log status.
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  /// Scheduled date (YYYY-MM-DD).
  @JsonKey(name: r'scheduledFor', required: true, includeIfNull: false)
  final String scheduledFor;

  /// Scheduled time (HH:mm).
  @JsonKey(name: r'scheduledTime', required: true, includeIfNull: true)
  final String? scheduledTime;

  /// Dose text.
  @JsonKey(name: r'doseText', required: true, includeIfNull: true)
  final String? doseText;

  /// Free-text note.
  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  /// Dose log source.
  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final String? source_;

  /// Taken time (ISO 8601).
  @JsonKey(name: r'takenAt', required: true, includeIfNull: true)
  final String? takenAt;

  /// Creation time (ISO 8601).
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Update time (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseDoseLogs &&
          other.id == id &&
          other.healthEventId == healthEventId &&
          other.currentMedicineId == currentMedicineId &&
          other.reminderId == reminderId &&
          other.status == status &&
          other.scheduledFor == scheduledFor &&
          other.scheduledTime == scheduledTime &&
          other.doseText == doseText &&
          other.note == note &&
          other.source_ == source_ &&
          other.takenAt == takenAt &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      (healthEventId == null ? 0 : healthEventId.hashCode) +
      (currentMedicineId == null ? 0 : currentMedicineId.hashCode) +
      (reminderId == null ? 0 : reminderId.hashCode) +
      status.hashCode +
      scheduledFor.hashCode +
      (scheduledTime == null ? 0 : scheduledTime.hashCode) +
      (doseText == null ? 0 : doseText.hashCode) +
      (note == null ? 0 : note.hashCode) +
      (source_ == null ? 0 : source_.hashCode) +
      (takenAt == null ? 0 : takenAt.hashCode) +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory UserDataExportResponseDoseLogs.fromJson(Map<String, dynamic> json) =>
      _$UserDataExportResponseDoseLogsFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataExportResponseDoseLogsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
