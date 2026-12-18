//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'report_insight_feedback_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReportInsightFeedbackResponse {
  /// Returns a new [ReportInsightFeedbackResponse] instance.
  ReportInsightFeedbackResponse({
    required this.targetType,

    required this.targetId,

    required this.feedback,

    required this.updatedAt,
  });

  @JsonKey(
    name: r'targetType',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ReportInsightFeedbackResponseTargetTypeEnum.unknownDefaultOpenApi,
  )
  final ReportInsightFeedbackResponseTargetTypeEnum targetType;

  @JsonKey(name: r'targetId', required: true, includeIfNull: false)
  final String targetId;

  @JsonKey(
    name: r'feedback',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        ReportInsightFeedbackResponseFeedbackEnum.unknownDefaultOpenApi,
  )
  final ReportInsightFeedbackResponseFeedbackEnum feedback;

  /// Last update time in ISO 8601 format.
  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReportInsightFeedbackResponse &&
          other.targetType == targetType &&
          other.targetId == targetId &&
          other.feedback == feedback &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      targetType.hashCode +
      targetId.hashCode +
      feedback.hashCode +
      updatedAt.hashCode;

  factory ReportInsightFeedbackResponse.fromJson(Map<String, dynamic> json) =>
      _$ReportInsightFeedbackResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ReportInsightFeedbackResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum ReportInsightFeedbackResponseTargetTypeEnum {
  @JsonValue(r'finding')
  finding(r'finding'),
  @JsonValue(r'pattern')
  pattern(r'pattern'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportInsightFeedbackResponseTargetTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum ReportInsightFeedbackResponseFeedbackEnum {
  @JsonValue(r'useful')
  useful(r'useful'),
  @JsonValue(r'not_applicable')
  notApplicable(r'not_applicable'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ReportInsightFeedbackResponseFeedbackEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
