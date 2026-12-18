//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/user_data_export_response_daily_records_attachments.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response_daily_records.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponseDailyRecords {
  /// Returns a new [UserDataExportResponseDailyRecords] instance.
  UserDataExportResponseDailyRecords({
    required this.id,

    required this.kind,

    required this.healthEventId,

    required this.occurredAt,

    required this.occurredTime,

    required this.title,

    required this.value,

    required this.unit,

    required this.note,

    required this.source_,

    required this.payload,

    required this.mealAnalysisStatus,

    required this.mealAnalysisUpdatedAt,

    required this.mealAnalysisFailureReason,

    required this.mealHeadline,

    required this.mealCalorieMin,

    required this.mealCalorieMax,

    required this.mealCalorieBucket,

    required this.attachments,

    required this.createdAt,

    required this.updatedAt,
  });

  /// Record id.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// Record kind.
  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final String kind;

  /// Linked health event id.
  @JsonKey(name: r'healthEventId', required: true, includeIfNull: true)
  final String? healthEventId;

  /// Occurred date (YYYY-MM-DD).
  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final String occurredAt;

  /// Occurred time (HH:mm).
  @JsonKey(name: r'occurredTime', required: true, includeIfNull: true)
  final String? occurredTime;

  /// Record title.
  @JsonKey(name: r'title', required: true, includeIfNull: true)
  final String? title;

  /// Record value.
  @JsonKey(name: r'value', required: true, includeIfNull: true)
  final String? value;

  /// Value unit.
  @JsonKey(name: r'unit', required: true, includeIfNull: true)
  final String? unit;

  /// Free-text note.
  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  /// Record source.
  @JsonKey(name: r'source', required: true, includeIfNull: true)
  final String? source_;

  /// Structured kind-specific payload.
  @JsonKey(name: r'payload', required: true, includeIfNull: true)
  final Map<String, Object>? payload;

  /// Meal analysis status.
  @JsonKey(name: r'mealAnalysisStatus', required: true, includeIfNull: true)
  final String? mealAnalysisStatus;

  /// Meal analysis update time (ISO 8601).
  @JsonKey(name: r'mealAnalysisUpdatedAt', required: true, includeIfNull: true)
  final String? mealAnalysisUpdatedAt;

  /// Meal analysis failure reason.
  @JsonKey(
    name: r'mealAnalysisFailureReason',
    required: true,
    includeIfNull: true,
  )
  final String? mealAnalysisFailureReason;

  /// Meal summary headline.
  @JsonKey(name: r'mealHeadline', required: true, includeIfNull: true)
  final String? mealHeadline;

  /// Meal energy estimate lower bound (kcal).
  @JsonKey(name: r'mealCalorieMin', required: true, includeIfNull: true)
  final num? mealCalorieMin;

  /// Meal energy estimate upper bound (kcal).
  @JsonKey(name: r'mealCalorieMax', required: true, includeIfNull: true)
  final num? mealCalorieMax;

  /// Meal energy bucket.
  @JsonKey(name: r'mealCalorieBucket', required: true, includeIfNull: true)
  final String? mealCalorieBucket;

  /// Record attachments.
  @JsonKey(name: r'attachments', required: true, includeIfNull: false)
  final List<UserDataExportResponseDailyRecordsAttachments> attachments;

  /// Creation time (ISO 8601).
  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  /// Update time (ISO 8601).
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponseDailyRecords &&
          other.id == id &&
          other.kind == kind &&
          other.healthEventId == healthEventId &&
          other.occurredAt == occurredAt &&
          other.occurredTime == occurredTime &&
          other.title == title &&
          other.value == value &&
          other.unit == unit &&
          other.note == note &&
          other.source_ == source_ &&
          other.payload == payload &&
          other.mealAnalysisStatus == mealAnalysisStatus &&
          other.mealAnalysisUpdatedAt == mealAnalysisUpdatedAt &&
          other.mealAnalysisFailureReason == mealAnalysisFailureReason &&
          other.mealHeadline == mealHeadline &&
          other.mealCalorieMin == mealCalorieMin &&
          other.mealCalorieMax == mealCalorieMax &&
          other.mealCalorieBucket == mealCalorieBucket &&
          other.attachments == attachments &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      (healthEventId == null ? 0 : healthEventId.hashCode) +
      occurredAt.hashCode +
      (occurredTime == null ? 0 : occurredTime.hashCode) +
      (title == null ? 0 : title.hashCode) +
      (value == null ? 0 : value.hashCode) +
      (unit == null ? 0 : unit.hashCode) +
      (note == null ? 0 : note.hashCode) +
      (source_ == null ? 0 : source_.hashCode) +
      (payload == null ? 0 : payload.hashCode) +
      (mealAnalysisStatus == null ? 0 : mealAnalysisStatus.hashCode) +
      (mealAnalysisUpdatedAt == null ? 0 : mealAnalysisUpdatedAt.hashCode) +
      (mealAnalysisFailureReason == null
          ? 0
          : mealAnalysisFailureReason.hashCode) +
      (mealHeadline == null ? 0 : mealHeadline.hashCode) +
      (mealCalorieMin == null ? 0 : mealCalorieMin.hashCode) +
      (mealCalorieMax == null ? 0 : mealCalorieMax.hashCode) +
      (mealCalorieBucket == null ? 0 : mealCalorieBucket.hashCode) +
      attachments.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory UserDataExportResponseDailyRecords.fromJson(
    Map<String, dynamic> json,
  ) => _$UserDataExportResponseDailyRecordsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$UserDataExportResponseDailyRecordsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
