//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'plan_list_response_items.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PlanListResponseItems {
  /// Returns a new [PlanListResponseItems] instance.
  PlanListResponseItems({
    required this.id,

    required this.title,

    required this.goal,

    required this.subtitle,

    required this.calories,

    required this.days,

    required this.mealsPerDay,

    required this.proteinG,

    required this.carbsG,

    required this.fatG,

    required this.tags,

    required this.difficulty,

    required this.active,

    required this.day,

    required this.createdAt,

    required this.updatedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'goal', required: true, includeIfNull: true)
  final String? goal;

  @JsonKey(name: r'subtitle', required: true, includeIfNull: true)
  final String? subtitle;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'calories', required: true, includeIfNull: false)
  final int calories;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final int days;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'mealsPerDay', required: true, includeIfNull: false)
  final int mealsPerDay;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'proteinG', required: true, includeIfNull: true)
  final int? proteinG;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'carbsG', required: true, includeIfNull: true)
  final int? carbsG;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'fatG', required: true, includeIfNull: true)
  final int? fatG;

  @JsonKey(name: r'tags', required: true, includeIfNull: false)
  final List<String> tags;

  @JsonKey(name: r'difficulty', required: true, includeIfNull: true)
  final String? difficulty;

  @JsonKey(name: r'active', required: true, includeIfNull: false)
  final bool active;

  // minimum: -9007199254740991
  // maximum: 9007199254740991
  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final int day;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final String createdAt;

  @JsonKey(name: r'updatedAt', required: true, includeIfNull: false)
  final String updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanListResponseItems &&
          other.id == id &&
          other.title == title &&
          other.goal == goal &&
          other.subtitle == subtitle &&
          other.calories == calories &&
          other.days == days &&
          other.mealsPerDay == mealsPerDay &&
          other.proteinG == proteinG &&
          other.carbsG == carbsG &&
          other.fatG == fatG &&
          other.tags == tags &&
          other.difficulty == difficulty &&
          other.active == active &&
          other.day == day &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      id.hashCode +
      title.hashCode +
      (goal == null ? 0 : goal.hashCode) +
      (subtitle == null ? 0 : subtitle.hashCode) +
      calories.hashCode +
      days.hashCode +
      mealsPerDay.hashCode +
      (proteinG == null ? 0 : proteinG.hashCode) +
      (carbsG == null ? 0 : carbsG.hashCode) +
      (fatG == null ? 0 : fatG.hashCode) +
      tags.hashCode +
      (difficulty == null ? 0 : difficulty.hashCode) +
      active.hashCode +
      day.hashCode +
      createdAt.hashCode +
      updatedAt.hashCode;

  factory PlanListResponseItems.fromJson(Map<String, dynamic> json) =>
      _$PlanListResponseItemsFromJson(json);

  Map<String, dynamic> toJson() => _$PlanListResponseItemsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
