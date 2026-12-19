//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/create_daily_record_request_attachments.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_daily_record_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateDailyRecordRequest {
  /// Returns a new [CreateDailyRecordRequest] instance.
  CreateDailyRecordRequest({
    required this.kind,

    required this.occurredAt,

    this.occurredTime,

    this.title,

    this.value,

    this.unit,

    this.note,

    this.source_,

    this.healthEventId,

    this.payload,

    this.attachments,
  });

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CreateDailyRecordRequestKindEnum.unknownDefaultOpenApi,
  )
  final CreateDailyRecordRequestKindEnum kind;

  /// Date in YYYY-MM-DD format. For sleep records this is the wake date (the morning the user wakes up from that sleep).
  @JsonKey(name: r'occurredAt', required: true, includeIfNull: false)
  final String occurredAt;

  /// Time in HH:mm 24-hour format. When omitted, UI flows may treat the record as date-only.
  @JsonKey(name: r'occurredTime', required: false, includeIfNull: false)
  final String? occurredTime;

  /// Short label.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  /// Measured value.
  @JsonKey(name: r'value', required: false, includeIfNull: false)
  final String? value;

  /// Unit label.
  @JsonKey(name: r'unit', required: false, includeIfNull: false)
  final String? unit;

  /// Free-text note.
  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  /// Record source. Defaults to \"manual\". Use \"apple_health\" or \"health_connect\" for auto-synced records.
  @JsonKey(name: r'source', required: false, includeIfNull: false)
  final String? source_;

  /// Optional active health event association.
  @JsonKey(name: r'healthEventId', required: false, includeIfNull: false)
  final String? healthEventId;

  /// Structured payload for kind-specific data. For sleep: { sleepType?: \"nightSleep\"|\"nap\", startedAt?: string, endedAt?: string, durationMinutes, quality?, sleepStages?: [{ stage: \"awake\"|\"rem\"|\"light\"|\"deep\", startAt: string, endAt: string }] }. endedAt must be later than startedAt; cross-midnight intervals are valid. sleepStages is optional, ordered, non-overlapping and at most 200 intervals; when startedAt/endedAt are present each stage must lie inside that interval. For symptom: { symptom?: string, severity?: \"mild\"|\"moderate\"|\"severe\"|\"unknown\", customLabel?: string } — symptom is a catalog code and severity is the only structured severity source (title/value are display text). For vital: { vitalType: \"heartRate\"|\"bloodPressure\"|\"bloodOxygen\"|\"bloodGlucose\"|\"bodyTemperature\"|\"weight\"|\"respiratoryRate\", value: number, unit: string, secondaryValue?: number, secondaryUnit?: string }. For activity: { activityType: \"steps\"|\"flightsClimbed\"|\"distance\"|\"exerciseTime\", value: number, unit: string }. For meal: the analysis is server-owned — the only accepted field is the dish list { mealAnalysis: { dishes: [{ name: string }] } }. Vital and activity payloads are optional for manual entry.
  @JsonKey(name: r'payload', required: false, includeIfNull: false)
  final Map<String, Object>? payload;

  /// Attachment metadata. File upload itself is handled separately.
  @JsonKey(name: r'attachments', required: false, includeIfNull: false)
  final List<CreateDailyRecordRequestAttachments>? attachments;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateDailyRecordRequest &&
          other.kind == kind &&
          other.occurredAt == occurredAt &&
          other.occurredTime == occurredTime &&
          other.title == title &&
          other.value == value &&
          other.unit == unit &&
          other.note == note &&
          other.source_ == source_ &&
          other.healthEventId == healthEventId &&
          other.payload == payload &&
          other.attachments == attachments;

  @override
  int get hashCode =>
      kind.hashCode +
      occurredAt.hashCode +
      occurredTime.hashCode +
      title.hashCode +
      value.hashCode +
      unit.hashCode +
      note.hashCode +
      source_.hashCode +
      (healthEventId == null ? 0 : healthEventId.hashCode) +
      payload.hashCode +
      attachments.hashCode;

  factory CreateDailyRecordRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateDailyRecordRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateDailyRecordRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CreateDailyRecordRequestKindEnum {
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

  const CreateDailyRecordRequestKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
