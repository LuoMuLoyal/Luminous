//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis_macros.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysisMacros {
  /// Returns a new [MealAnalysisResponseAnalysisMacros] instance.
  MealAnalysisResponseAnalysisMacros({
    required this.carbsG,

    required this.proteinG,

    required this.fatG,

    required this.fiberG,
  });

  // minimum: 0
  // maximum: 1000
  @JsonKey(name: r'carbsG', required: true, includeIfNull: true)
  final num? carbsG;

  // minimum: 0
  // maximum: 1000
  @JsonKey(name: r'proteinG', required: true, includeIfNull: true)
  final num? proteinG;

  // minimum: 0
  // maximum: 1000
  @JsonKey(name: r'fatG', required: true, includeIfNull: true)
  final num? fatG;

  // minimum: 0
  // maximum: 1000
  @JsonKey(name: r'fiberG', required: true, includeIfNull: true)
  final num? fiberG;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysisMacros &&
          other.carbsG == carbsG &&
          other.proteinG == proteinG &&
          other.fatG == fatG &&
          other.fiberG == fiberG;

  @override
  int get hashCode =>
      (carbsG == null ? 0 : carbsG.hashCode) +
      (proteinG == null ? 0 : proteinG.hashCode) +
      (fatG == null ? 0 : fatG.hashCode) +
      (fiberG == null ? 0 : fiberG.hashCode);

  factory MealAnalysisResponseAnalysisMacros.fromJson(
    Map<String, dynamic> json,
  ) => _$MealAnalysisResponseAnalysisMacrosFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MealAnalysisResponseAnalysisMacrosToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
