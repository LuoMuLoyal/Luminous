//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis_facets.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysisFacets {
  /// Returns a new [MealAnalysisResponseAnalysisFacets] instance.
  MealAnalysisResponseAnalysisFacets({
    this.carb,

    this.fat,

    this.protein,

    this.vegetable,

    this.fruit,

    this.fried,

    this.sugar,

    this.sodium,

    this.portion,

    this.balance,

    this.other,
  });

  @JsonKey(
    name: r'carb',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsCarbEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsCarbEnum? carb;

  @JsonKey(
    name: r'fat',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsFatEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsFatEnum? fat;

  @JsonKey(
    name: r'protein',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsProteinEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsProteinEnum? protein;

  @JsonKey(
    name: r'vegetable',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsVegetableEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsVegetableEnum? vegetable;

  @JsonKey(
    name: r'fruit',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsFruitEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsFruitEnum? fruit;

  @JsonKey(
    name: r'fried',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsFriedEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsFriedEnum? fried;

  @JsonKey(
    name: r'sugar',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsSugarEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsSugarEnum? sugar;

  @JsonKey(
    name: r'sodium',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsSodiumEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsSodiumEnum? sodium;

  @JsonKey(
    name: r'portion',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsPortionEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsPortionEnum? portion;

  @JsonKey(
    name: r'balance',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsBalanceEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsBalanceEnum? balance;

  @JsonKey(
    name: r'other',
    required: false,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisFacetsOtherEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisFacetsOtherEnum? other;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysisFacets &&
          other.carb == carb &&
          other.fat == fat &&
          other.protein == protein &&
          other.vegetable == vegetable &&
          other.fruit == fruit &&
          other.fried == fried &&
          other.sugar == sugar &&
          other.sodium == sodium &&
          other.portion == portion &&
          other.balance == balance &&
          other.other == other;

  @override
  int get hashCode =>
      carb.hashCode +
      fat.hashCode +
      protein.hashCode +
      vegetable.hashCode +
      fruit.hashCode +
      fried.hashCode +
      sugar.hashCode +
      sodium.hashCode +
      portion.hashCode +
      balance.hashCode +
      other.hashCode;

  factory MealAnalysisResponseAnalysisFacets.fromJson(
    Map<String, dynamic> json,
  ) => _$MealAnalysisResponseAnalysisFacetsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MealAnalysisResponseAnalysisFacetsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MealAnalysisResponseAnalysisFacetsCarbEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsCarbEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsFatEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsFatEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsProteinEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsProteinEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsVegetableEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsVegetableEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsFruitEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsFruitEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsFriedEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsFriedEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsSugarEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsSugarEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsSodiumEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsSodiumEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsPortionEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsPortionEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsBalanceEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsBalanceEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisFacetsOtherEnum {
  @JsonValue(r'low')
  low(r'low'),
  @JsonValue(r'ok')
  ok(r'ok'),
  @JsonValue(r'high')
  high(r'high'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisFacetsOtherEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
