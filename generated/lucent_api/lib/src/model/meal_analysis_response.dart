//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:lucent_api/src/model/meal_analysis_response_analysis.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponse {
  /// Returns a new [MealAnalysisResponse] instance.
  MealAnalysisResponse({required this.recordId, required this.analysis});

  @JsonKey(name: r'recordId', required: true, includeIfNull: false)
  final String recordId;

  @JsonKey(name: r'analysis', required: true, includeIfNull: true)
  final MealAnalysisResponseAnalysis? analysis;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponse &&
          other.recordId == recordId &&
          other.analysis == analysis;

  @override
  int get hashCode =>
      recordId.hashCode + (analysis == null ? 0 : analysis.hashCode);

  factory MealAnalysisResponse.fromJson(Map<String, dynamic> json) =>
      _$MealAnalysisResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MealAnalysisResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
