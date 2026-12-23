//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dose_slot_stats_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DoseSlotStatsResponse {
  /// Returns a new [DoseSlotStatsResponse] instance.
  DoseSlotStatsResponse({
    required this.value,

    required this.state,

    required this.coverage,

    required this.sources,

    required this.observedCount,

    required this.expectedCount,

    required this.takenCount,

    required this.skippedCount,

    required this.unconfirmedCount,

    required this.overdueUnconfirmedCount,

    required this.windowStart,

    required this.windowEnd,
  });

  /// Adherence percentage (0-100), or null when no slot is due.
  @JsonKey(name: r'value', required: true, includeIfNull: true)
  final num? value;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DoseSlotStatsResponseStateEnum.unknownDefaultOpenApi,
  )
  final DoseSlotStatsResponseStateEnum state;

  @JsonKey(
    name: r'coverage',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DoseSlotStatsResponseCoverageEnum.unknownDefaultOpenApi,
  )
  final DoseSlotStatsResponseCoverageEnum coverage;

  @JsonKey(name: r'sources', required: true, includeIfNull: false)
  final List<DoseSlotStatsResponseSourcesEnum> sources;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'observedCount', required: true, includeIfNull: false)
  final int observedCount;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'expectedCount', required: true, includeIfNull: true)
  final int? expectedCount;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'takenCount', required: true, includeIfNull: false)
  final int takenCount;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'skippedCount', required: true, includeIfNull: false)
  final int skippedCount;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'unconfirmedCount', required: true, includeIfNull: false)
  final int unconfirmedCount;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(
    name: r'overdueUnconfirmedCount',
    required: true,
    includeIfNull: false,
  )
  final int overdueUnconfirmedCount;

  @JsonKey(name: r'windowStart', required: true, includeIfNull: false)
  final String windowStart;

  @JsonKey(name: r'windowEnd', required: true, includeIfNull: false)
  final String windowEnd;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoseSlotStatsResponse &&
          other.value == value &&
          other.state == state &&
          other.coverage == coverage &&
          other.sources == sources &&
          other.observedCount == observedCount &&
          other.expectedCount == expectedCount &&
          other.takenCount == takenCount &&
          other.skippedCount == skippedCount &&
          other.unconfirmedCount == unconfirmedCount &&
          other.overdueUnconfirmedCount == overdueUnconfirmedCount &&
          other.windowStart == windowStart &&
          other.windowEnd == windowEnd;

  @override
  int get hashCode =>
      (value == null ? 0 : value.hashCode) +
      state.hashCode +
      coverage.hashCode +
      sources.hashCode +
      observedCount.hashCode +
      (expectedCount == null ? 0 : expectedCount.hashCode) +
      takenCount.hashCode +
      skippedCount.hashCode +
      unconfirmedCount.hashCode +
      overdueUnconfirmedCount.hashCode +
      windowStart.hashCode +
      windowEnd.hashCode;

  factory DoseSlotStatsResponse.fromJson(Map<String, dynamic> json) =>
      _$DoseSlotStatsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$DoseSlotStatsResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DoseSlotStatsResponseStateEnum {
  @JsonValue(r'observed')
  observed(r'observed'),
  @JsonValue(r'unknown')
  unknown(r'unknown'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DoseSlotStatsResponseStateEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum DoseSlotStatsResponseCoverageEnum {
  @JsonValue(r'sufficient')
  sufficient(r'sufficient'),
  @JsonValue(r'partial')
  partial(r'partial'),
  @JsonValue(r'none')
  none(r'none'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DoseSlotStatsResponseCoverageEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum DoseSlotStatsResponseSourcesEnum {
  @JsonValue(r'manual')
  manual(r'manual'),
  @JsonValue(r'health_platform')
  healthPlatform(r'health_platform'),
  @JsonValue(r'reminder_plan')
  reminderPlan(r'reminder_plan'),
  @JsonValue(r'derived')
  derived(r'derived'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DoseSlotStatsResponseSourcesEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
