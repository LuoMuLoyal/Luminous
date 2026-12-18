//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_dashboard_response_findings_evidence.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportDashboardResponseFindingsEvidence {
  /// Returns a new [ReportDashboardResponseFindingsEvidence] instance.
  ReportDashboardResponseFindingsEvidence({
    required this.kind,

    required this.date,

    required this.recordId,
  });

  /// Tracked dimension the evidence belongs to.
  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ReportDashboardResponseFindingsEvidenceKindEnum.unknownDefaultOpenApi,
  )
  final ReportDashboardResponseFindingsEvidenceKindEnum kind;

  /// Calendar date of the observation in YYYY-MM-DD format.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  /// Daily record id when the evidence comes from a daily record; null for plan-derived evidence such as dose slots.
  @JsonKey(name: r'recordId', required: true, includeIfNull: true)
  final String? recordId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDashboardResponseFindingsEvidence &&
          other.kind == kind &&
          other.date == date &&
          other.recordId == recordId;

  @override
  int get hashCode =>
      kind.hashCode +
      date.hashCode +
      (recordId == null ? 0 : recordId.hashCode);

  factory ReportDashboardResponseFindingsEvidence.fromJson(
    Map<String, dynamic> json,
  ) => _$ReportDashboardResponseFindingsEvidenceFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ReportDashboardResponseFindingsEvidenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Tracked dimension the evidence belongs to.
enum ReportDashboardResponseFindingsEvidenceKindEnum {
  @JsonValue(r'medication')
  medication(r'medication'),
  @JsonValue(r'water')
  water(r'water'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'mood')
  mood(r'mood'),
  @JsonValue(r'symptom')
  symptom(r'symptom'),
  @JsonValue(r'meal')
  meal(r'meal'),
  @JsonValue(r'activity')
  activity(r'activity'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportDashboardResponseFindingsEvidenceKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
