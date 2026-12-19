//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_plan_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdatePlanRequest {
  /// Returns a new [UpdatePlanRequest] instance.
  UpdatePlanRequest({
    this.title,

    this.goal,

    this.subtitle,

    this.calories,

    this.days,

    this.mealsPerDay,

    this.proteinG,

    this.carbsG,

    this.fatG,

    this.tags,

    this.difficulty,

    this.active,

    this.day,
  });

  /// Plan title.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final String? title;

  /// Plan goal label.
  @JsonKey(name: r'goal', required: false, includeIfNull: false)
  final String? goal;

  /// Optional subtitle.
  @JsonKey(name: r'subtitle', required: false, includeIfNull: false)
  final String? subtitle;

  /// Daily calorie target.
  // minimum: 1
  // maximum: 20000
  @JsonKey(name: r'calories', required: false, includeIfNull: false)
  final int? calories;

  /// Plan duration in days.
  // minimum: 1
  // maximum: 365
  @JsonKey(name: r'days', required: false, includeIfNull: false)
  final int? days;

  /// Meals per day.
  // minimum: 1
  // maximum: 12
  @JsonKey(name: r'mealsPerDay', required: false, includeIfNull: false)
  final int? mealsPerDay;

  // minimum: 0
  // maximum: 2000
  @JsonKey(name: r'proteinG', required: false, includeIfNull: false)
  final int? proteinG;

  // minimum: 0
  // maximum: 2000
  @JsonKey(name: r'carbsG', required: false, includeIfNull: false)
  final int? carbsG;

  // minimum: 0
  // maximum: 2000
  @JsonKey(name: r'fatG', required: false, includeIfNull: false)
  final int? fatG;

  @JsonKey(name: r'tags', required: false, includeIfNull: false)
  final List<String>? tags;

  @JsonKey(name: r'difficulty', required: false, includeIfNull: false)
  final String? difficulty;

  @JsonKey(name: r'active', required: false, includeIfNull: false)
  final bool? active;

  // minimum: 1
  // maximum: 365
  @JsonKey(name: r'day', required: false, includeIfNull: false)
  final int? day;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdatePlanRequest &&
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
          other.day == day;

  @override
  int get hashCode =>
      title.hashCode +
      (goal == null ? 0 : goal.hashCode) +
      (subtitle == null ? 0 : subtitle.hashCode) +
      calories.hashCode +
      days.hashCode +
      mealsPerDay.hashCode +
      (proteinG == null ? 0 : proteinG.hashCode) +
      (carbsG == null ? 0 : carbsG.hashCode) +
      (fatG == null ? 0 : fatG.hashCode) +
      (tags == null ? 0 : tags.hashCode) +
      (difficulty == null ? 0 : difficulty.hashCode) +
      active.hashCode +
      day.hashCode;

  factory UpdatePlanRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdatePlanRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdatePlanRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
