//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/update_daily_record_request_attachments.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_daily_record_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateDailyRecordRequest {
  /// Returns a new [UpdateDailyRecordRequest] instance.
  UpdateDailyRecordRequest({
    this.kind,

    this.occurredAt,

    this.occurredTime,

    this.title,

    this.value,

    this.unit,

    this.note,

    this.payload,

    this.healthEventId,

    this.attachments,
  });

  @JsonKey(
    name: r'kind',
    required: false,
    includeIfNull: false,
    unknownEnumValue: UpdateDailyRecordRequestKindEnum.unknownDefaultOpenApi,
  )
  final UpdateDailyRecordRequestKindEnum? kind;

  /// Date in YYYY-MM-DD format.
  @JsonKey(name: r'occurredAt', required: false, includeIfNull: false)
  final String? occurredAt;

  /// Time in HH:mm 24-hour format. Use null to clear.
  @JsonKey(name: r'occurredTime', required: false, includeIfNull: false)
  final String? occurredTime;

  /// Short label. Use null to clear.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  /// Measured value. Use null to clear.
  @JsonKey(name: r'value', required: false, includeIfNull: false)
  final String? value;

  /// Unit label. Use null to clear.
  @JsonKey(name: r'unit', required: false, includeIfNull: false)
  final String? unit;

  /// Free-text note. Use null to clear.
  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  /// Structured payload for kind-specific data. Sleep accepts sleepType (nightSleep|nap), startedAt, endedAt, durationMinutes, optional quality and optional ordered non-overlapping sleepStages [{ stage: \"awake\"|\"rem\"|\"light\"|\"deep\", startAt, endAt }] (at most 200 intervals, within startedAt/endedAt when present). endedAt must be later than startedAt. Meal accepts only the dish list { mealAnalysis: { dishes: [{ name: string }] } }: the analysis itself is server-owned, and sending attachments with exactly one image re-runs the analysis.
  @JsonKey(name: r'payload', required: false, includeIfNull: false)
  final Map<String, Object>? payload;

  /// Active health event association. Use null to clear.
  @JsonKey(name: r'healthEventId', required: false, includeIfNull: false)
  final String? healthEventId;

  /// Replacement attachment metadata list. Omit to keep existing attachments; send [] to clear.
  @JsonKey(name: r'attachments', required: false, includeIfNull: false)
  final List<UpdateDailyRecordRequestAttachments>? attachments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateDailyRecordRequest &&
          other.kind == kind &&
          other.occurredAt == occurredAt &&
          other.occurredTime == occurredTime &&
          other.title == title &&
          other.value == value &&
          other.unit == unit &&
          other.note == note &&
          other.payload == payload &&
          other.healthEventId == healthEventId &&
          other.attachments == attachments;

  @override
  int get hashCode =>
      kind.hashCode +
      occurredAt.hashCode +
      (occurredTime == null ? 0 : occurredTime.hashCode) +
      (title == null ? 0 : title.hashCode) +
      (value == null ? 0 : value.hashCode) +
      (unit == null ? 0 : unit.hashCode) +
      (note == null ? 0 : note.hashCode) +
      (payload == null ? 0 : payload.hashCode) +
      (healthEventId == null ? 0 : healthEventId.hashCode) +
      attachments.hashCode;

  factory UpdateDailyRecordRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateDailyRecordRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateDailyRecordRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum UpdateDailyRecordRequestKindEnum {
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

  const UpdateDailyRecordRequestKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
