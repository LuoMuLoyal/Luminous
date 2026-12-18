//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/report_dashboard_response_findings_evidence.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_dashboard_response_findings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportDashboardResponseFindings {
  /// Returns a new [ReportDashboardResponseFindings] instance.
  ReportDashboardResponseFindings({
    required this.id,

    required this.kind,

    required this.title,

    required this.body,

    required this.evidence,

    required this.feedback,
  });

  /// Stable rule identifier of this finding, e.g. \"hydration_low\". Stable across requests and languages; safe to reference.
  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ReportDashboardResponseFindingsKindEnum.unknownDefaultOpenApi,
  )
  final ReportDashboardResponseFindingsKindEnum kind;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  /// Auditable references behind this finding, expandable by the client.
  @JsonKey(name: r'evidence', required: true, includeIfNull: false)
  final List<ReportDashboardResponseFindingsEvidence> evidence;

  /// Latest feedback the user left for this finding, or null.
  @JsonKey(
    name: r'feedback',
    required: true,
    includeIfNull: true,
    unknownEnumValue:
        ReportDashboardResponseFindingsFeedbackEnum.unknownDefaultOpenApi,
  )
  final ReportDashboardResponseFindingsFeedbackEnum? feedback;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportDashboardResponseFindings &&
          other.id == id &&
          other.kind == kind &&
          other.title == title &&
          other.body == body &&
          other.evidence == evidence &&
          other.feedback == feedback;

  @override
  int get hashCode =>
      id.hashCode +
      kind.hashCode +
      title.hashCode +
      body.hashCode +
      evidence.hashCode +
      (feedback == null ? 0 : feedback.hashCode);

  factory ReportDashboardResponseFindings.fromJson(Map<String, dynamic> json) =>
      _$ReportDashboardResponseFindingsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ReportDashboardResponseFindingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ReportDashboardResponseFindingsKindEnum {
  @JsonValue(r'medication')
  medication(r'medication'),
  @JsonValue(r'hydration')
  hydration(r'hydration'),
  @JsonValue(r'sleep')
  sleep(r'sleep'),
  @JsonValue(r'general')
  general(r'general'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportDashboardResponseFindingsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Latest feedback the user left for this finding, or null.
enum ReportDashboardResponseFindingsFeedbackEnum {
  @JsonValue(r'useful')
  useful(r'useful'),
  @JsonValue(r'not_applicable')
  notApplicable(r'not_applicable'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportDashboardResponseFindingsFeedbackEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
