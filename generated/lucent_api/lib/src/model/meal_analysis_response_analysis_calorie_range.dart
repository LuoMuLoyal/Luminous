//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis_calorie_range.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysisCalorieRange {
  /// Returns a new [MealAnalysisResponseAnalysisCalorieRange] instance.
  MealAnalysisResponseAnalysisCalorieRange({
    required this.min,

    required this.max,

    required this.unit,

    required this.bucket,
  });

  // minimum: 0
  // maximum: 5000
  @JsonKey(name: r'min', required: true, includeIfNull: false)
  final int min;

  // minimum: 0
  // maximum: 5000
  @JsonKey(name: r'max', required: true, includeIfNull: false)
  final int max;

  @JsonKey(
    name: r'unit',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisCalorieRangeUnitEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisCalorieRangeUnitEnum unit;

  @JsonKey(
    name: r'bucket',
    required: true,
    includeIfNull: false,
    unknownEnumValue: MealAnalysisResponseAnalysisCalorieRangeBucketEnum
        .unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisCalorieRangeBucketEnum bucket;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysisCalorieRange &&
          other.min == min &&
          other.max == max &&
          other.unit == unit &&
          other.bucket == bucket;

  @override
  int get hashCode =>
      min.hashCode + max.hashCode + unit.hashCode + bucket.hashCode;

  factory MealAnalysisResponseAnalysisCalorieRange.fromJson(
    Map<String, dynamic> json,
  ) => _$MealAnalysisResponseAnalysisCalorieRangeFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MealAnalysisResponseAnalysisCalorieRangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MealAnalysisResponseAnalysisCalorieRangeUnitEnum {
  @JsonValue(r'kcal')
  kcal(r'kcal'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisCalorieRangeUnitEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisCalorieRangeBucketEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'medium')
  medium(r'medium'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisCalorieRangeBucketEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
