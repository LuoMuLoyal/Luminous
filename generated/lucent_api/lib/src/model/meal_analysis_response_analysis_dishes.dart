//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis_dishes.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysisDishes {
  /// Returns a new [MealAnalysisResponseAnalysisDishes] instance.
  MealAnalysisResponseAnalysisDishes({
    required this.name,

    required this.source_,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisDishesSource_Enum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisDishesSource_Enum source_;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysisDishes &&
          other.name == name &&
          other.source_ == source_;

  @override
  int get hashCode => name.hashCode + source_.hashCode;

  factory MealAnalysisResponseAnalysisDishes.fromJson(
    Map<String, dynamic> json,
  ) => _$MealAnalysisResponseAnalysisDishesFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MealAnalysisResponseAnalysisDishesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MealAnalysisResponseAnalysisDishesSource_Enum {
  @JsonValue(r'model')
  model(r'model'),
  @JsonValue(r'user')
  user(r'user'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisDishesSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}
