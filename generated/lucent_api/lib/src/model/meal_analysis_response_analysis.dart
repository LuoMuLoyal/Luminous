//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/meal_analysis_response_analysis_calorie_range.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_items.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_dishes.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_facets.dart';
import 'package:lucent_api/src/model/meal_analysis_response_analysis_macros.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysis {
  /// Returns a new [MealAnalysisResponseAnalysis] instance.
  MealAnalysisResponseAnalysis({
    required this.version,

    required this.analysisStatus,

    required this.analyzedAt,

    required this.sourceRevision,

    required this.model,

    required this.promptVersion,

    required this.locale,

    required this.failureReason,

    required this.calorieRange,

    required this.macros,

    required this.dishes,

    required this.items,

    required this.facets,
  });

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final int version;

  @JsonKey(
    name: r'analysisStatus',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisAnalysisStatusEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisAnalysisStatusEnum analysisStatus;

  @JsonKey(name: r'analyzedAt', required: true, includeIfNull: true)
  final String? analyzedAt;

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'sourceRevision', required: true, includeIfNull: false)
  final int sourceRevision;

  @JsonKey(name: r'model', required: true, includeIfNull: true)
  final String? model;

  @JsonKey(name: r'promptVersion', required: true, includeIfNull: false)
  final String promptVersion;

  @JsonKey(name: r'locale', required: true, includeIfNull: true)
  final String? locale;

  @JsonKey(
    name: r'failureReason',
    required: true,
    includeIfNull: true,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFailureReasonEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFailureReasonEnum? failureReason;

  @JsonKey(name: r'calorieRange', required: true, includeIfNull: true)
  final MealAnalysisResponseAnalysisCalorieRange? calorieRange;

  @JsonKey(name: r'macros', required: true, includeIfNull: true)
  final MealAnalysisResponseAnalysisMacros? macros;

  @JsonKey(name: r'dishes', required: true, includeIfNull: false)
  final List<MealAnalysisResponseAnalysisDishes> dishes;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MealAnalysisResponseAnalysisItems> items;

  @JsonKey(name: r'facets', required: true, includeIfNull: false)
  final MealAnalysisResponseAnalysisFacets facets;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysis &&
          other.version == version &&
          other.analysisStatus == analysisStatus &&
          other.analyzedAt == analyzedAt &&
          other.sourceRevision == sourceRevision &&
          other.model == model &&
          other.promptVersion == promptVersion &&
          other.locale == locale &&
          other.failureReason == failureReason &&
          other.calorieRange == calorieRange &&
          other.macros == macros &&
          other.dishes == dishes &&
          other.items == items &&
          other.facets == facets;

  @override
  int get hashCode =>
      version.hashCode +
      analysisStatus.hashCode +
      (analyzedAt == null ? 0 : analyzedAt.hashCode) +
      sourceRevision.hashCode +
      (model == null ? 0 : model.hashCode) +
      promptVersion.hashCode +
      (locale == null ? 0 : locale.hashCode) +
      (failureReason == null ? 0 : failureReason.hashCode) +
      (calorieRange == null ? 0 : calorieRange.hashCode) +
      (macros == null ? 0 : macros.hashCode) +
      dishes.hashCode +
      items.hashCode +
      facets.hashCode;

  factory MealAnalysisResponseAnalysis.fromJson(Map<String, dynamic> json) =>
      _$MealAnalysisResponseAnalysisFromJson(json);

  Map<String, dynamic> toJson() => _$MealAnalysisResponseAnalysisToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MealAnalysisResponseAnalysisAnalysisStatusEnum {
  @JsonValue(r'analyzing')
  analyzing(r'analyzing'),
  @JsonValue(r'analyzed')
  analyzed(r'analyzed'),
  @JsonValue(r'analysis_failed')
  analysisFailed(r'analysis_failed'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisAnalysisStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFailureReasonEnum {
  @JsonValue(r'image_count_invalid')
  imageCountInvalid(r'image_count_invalid'),
  @JsonValue(r'vision_unavailable')
  visionUnavailable(r'vision_unavailable'),
  @JsonValue(r'model_failed')
  modelFailed(r'model_failed'),
  @JsonValue(r'model_timeout')
  modelTimeout(r'model_timeout'),
  @JsonValue(r'job_lost')
  jobLost(r'job_lost'),
  @JsonValue(r'invalid_output')
  invalidOutput(r'invalid_output'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFailureReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
