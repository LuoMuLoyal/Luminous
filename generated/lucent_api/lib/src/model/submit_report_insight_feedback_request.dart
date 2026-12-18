//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'submit_report_insight_feedback_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubmitReportInsightFeedbackRequest {
  /// Returns a new [SubmitReportInsightFeedbackRequest] instance.
  SubmitReportInsightFeedbackRequest({
    required this.targetType,

    required this.targetId,

    required this.feedback,
  });

  /// Whether the target insight is a finding or a pattern.
  @JsonKey(
    name: r'targetType',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        SubmitReportInsightFeedbackRequestTargetTypeEnum.unknownDefaultOpenApi,
  )
  final SubmitReportInsightFeedbackRequestTargetTypeEnum targetType;

  /// Stable insight identifier from the dashboard payload, e.g. \"hydration_low\" or \"hydration_trend\".
  @JsonKey(name: r'targetId', required: true, includeIfNull: false)
  final String targetId;

  /// useful when the insight is relevant, not_applicable when it does not fit this user.
  @JsonKey(
    name: r'feedback',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        SubmitReportInsightFeedbackRequestFeedbackEnum.unknownDefaultOpenApi,
  )
  final SubmitReportInsightFeedbackRequestFeedbackEnum feedback;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubmitReportInsightFeedbackRequest &&
          other.targetType == targetType &&
          other.targetId == targetId &&
          other.feedback == feedback;

  @override
  int get hashCode =>
      targetType.hashCode + targetId.hashCode + feedback.hashCode;

  factory SubmitReportInsightFeedbackRequest.fromJson(
    Map<String, dynamic> json,
  ) => _$SubmitReportInsightFeedbackRequestFromJson(json);

  Map<String, dynamic> toJson() =>
      _$SubmitReportInsightFeedbackRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Whether the target insight is a finding or a pattern.
enum SubmitReportInsightFeedbackRequestTargetTypeEnum {
  @JsonValue(r'finding')
  finding(r'finding'),
  @JsonValue(r'pattern')
  pattern(r'pattern'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const SubmitReportInsightFeedbackRequestTargetTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// useful when the insight is relevant, not_applicable when it does not fit this user.
enum SubmitReportInsightFeedbackRequestFeedbackEnum {
  @JsonValue(r'useful')
  useful(r'useful'),
  @JsonValue(r'not_applicable')
  notApplicable(r'not_applicable'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const SubmitReportInsightFeedbackRequestFeedbackEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
