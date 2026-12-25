//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meal_analysis_response_analysis_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MealAnalysisResponseAnalysisItems {
  /// Returns a new [MealAnalysisResponseAnalysisItems] instance.
  MealAnalysisResponseAnalysisItems({
    required this.rank,

    required this.kind,

    required this.polarity,

    required this.headline,

    required this.detail,
  });

  // minimum: 0
  // maximum: 9007199254740991
  @JsonKey(name: r'rank', required: true, includeIfNull: false)
  final int rank;

  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisItemsKindEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisItemsKindEnum kind;

  @JsonKey(
    name: r'polarity',
    required: true,
    includeIfNull: false,
    unknownEnumValue:
        MealAnalysisResponseAnalysisItemsPolarityEnum.unknownDefaultOpenApi,
  )
  final MealAnalysisResponseAnalysisItemsPolarityEnum polarity;

  @JsonKey(name: r'headline', required: true, includeIfNull: false)
  final String headline;

  @JsonKey(name: r'detail', required: true, includeIfNull: false)
  final String detail;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealAnalysisResponseAnalysisItems &&
          other.rank == rank &&
          other.kind == kind &&
          other.polarity == polarity &&
          other.headline == headline &&
          other.detail == detail;

  @override
  int get hashCode =>
      rank.hashCode +
      kind.hashCode +
      polarity.hashCode +
      headline.hashCode +
      detail.hashCode;

  factory MealAnalysisResponseAnalysisItems.fromJson(
    Map<String, dynamic> json,
  ) => _$MealAnalysisResponseAnalysisItemsFromJson(json);

  Map<String, dynamic> toJson() =>
      _$MealAnalysisResponseAnalysisItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MealAnalysisResponseAnalysisItemsKindEnum {
  @JsonValue(r'carb')
  carb(r'carb'),
  @JsonValue(r'fat')
  fat(r'fat'),
  @JsonValue(r'protein')
  protein(r'protein'),
  @JsonValue(r'vegetable')
  vegetable(r'vegetable'),
  @JsonValue(r'fruit')
  fruit(r'fruit'),
  @JsonValue(r'fried')
  fried(r'fried'),
  @JsonValue(r'sugar')
  sugar(r'sugar'),
  @JsonValue(r'sodium')
  sodium(r'sodium'),
  @JsonValue(r'portion')
  portion(r'portion'),
  @JsonValue(r'balance')
  balance(r'balance'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisItemsKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum MealAnalysisResponseAnalysisItemsPolarityEnum {
  @JsonValue(r'good')
  good(r'good'),
  @JsonValue(r'watch')
  watch(r'watch'),
  @JsonValue(r'neutral')
  neutral(r'neutral'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MealAnalysisResponseAnalysisItemsPolarityEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
