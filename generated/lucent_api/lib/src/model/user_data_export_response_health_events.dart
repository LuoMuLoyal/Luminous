//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/user_data_export_response_health_events_check_ins.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_health_events.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseHealthEvents {
  /// Returns a new [UserDataExportResponseHealthEvents] instance.
  UserDataExportResponseHealthEvents({
    required this.id,

    required this.title,

    required this.kind,

    required this.status,

    required this.startedAt,

    required this.endedAt,

    required this.outcome,

    required this.reasonRecordId,

    required this.currentMedicineIds,

    required this.checkIns,
  });

  /// Health event id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Event title.
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  /// Event kind.
  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final String kind;

  /// Event status.
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  /// Start time (ISO 8601).
  @JsonKey(name: r'startedAt', required: true, includeIfNull: false)
  final String startedAt;

  /// End time (ISO 8601).
  @JsonKey(name: r'endedAt', required: true, includeIfNull: true)
  final String? endedAt;

  /// Final outcome.
  @JsonKey(name: r'outcome', required: true, includeIfNull: true)
  final String? outcome;

  /// Reason record id when linked.
  @JsonKey(name: r'reasonRecordId', required: true, includeIfNull: true)
  final String? reasonRecordId;

  /// Linked current medicine ids.
  @JsonKey(name: r'currentMedicineIds', required: true, includeIfNull: false)
  final List<String> currentMedicineIds;

  /// Daily check-in history.
  @JsonKey(name: r'checkIns', required: true, includeIfNull: false)
  final List<UserDataExportResponseHealthEventsCheckIns> checkIns;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseHealthEvents &&
          other.id == id &&
          other.title == title &&
          other.kind == kind &&
          other.status == status &&
          other.startedAt == startedAt &&
          other.endedAt == endedAt &&
          other.outcome == outcome &&
          other.reasonRecordId == reasonRecordId &&
          other.currentMedicineIds == currentMedicineIds &&
          other.checkIns == checkIns;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      kind.hashCode +
      status.hashCode +
      startedAt.hashCode +
      (endedAt == null ? 0 : endedAt.hashCode) +
      (outcome == null ? 0 : outcome.hashCode) +
      (reasonRecordId == null ? 0 : reasonRecordId.hashCode) +
      currentMedicineIds.hashCode +
      checkIns.hashCode;

  factory UserDataExportResponseHealthEvents.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseHealthEventsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseHealthEventsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
