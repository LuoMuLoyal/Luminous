// Ported from qtuwn/Calories-Tracking (https://github.com/qtuwn/Calories-Tracking),
// commit 2897c97. Copyright (c) 2026 qtuwn. MIT License.
//
// Adapted for Luminous: string gender/goalType fields became enums, activity
// level is an injected enum, and localized warning strings became typed
// [GoalWarning] values for the presentation layer to localize.

/// Biological sex used by the Mifflin-St Jeor equation.
enum Gender { male, female }

/// Weight-management goal direction.
enum GoalType { lose, maintain, gain }

/// Standard activity multipliers applied to BMR to obtain TDEE.
enum ActivityLevel {
  sedentary(1.2),
  lightlyActive(1.375),
  moderatelyActive(1.55),
  veryActive(1.725),
  extraActive(1.9);

  const ActivityLevel(this.multiplier);

  final double multiplier;
}

/// Safety warnings emitted when the calculator clamps a requested plan.
enum GoalWarning {
  /// The requested weekly pace was outside the safe deficit/surplus bounds.
  paceClamped,

  /// The final calorie target was clamped to a floor or ceiling.
  targetCaloriesClamped,
}

/// Input model for BMR calculation.
final class BmrInputs {
  const BmrInputs({
    required this.weightKg,
    required this.heightCm,
    required this.age,
    required this.gender,
  });

  final double weightKg;
  final int heightCm;
  final int age;
  final Gender gender;
}

/// Input model for goal calculation.
///
/// [bmr] and [tdee] are optional overrides; when omitted they are derived from
/// the companion [BmrInputs] and [activityLevel]. [paceKgPerWeek] defaults to
/// [GoalCalculator.getSafeDefaultPace] for [goalType].
final class GoalInputs {
  const GoalInputs({
    required this.goalType,
    required this.gender,
    this.activityLevel = ActivityLevel.sedentary,
    this.bmr,
    this.tdee,
    this.paceKgPerWeek,
  });

  final GoalType goalType;
  final Gender gender;
  final ActivityLevel activityLevel;
  final double? bmr;
  final double? tdee;
  final double? paceKgPerWeek;
}

/// Macronutrient targets in grams.
final class MacroGrams {
  const MacroGrams({
    required this.protein,
    required this.fat,
    required this.carb,
  });

  final double protein;
  final double fat;
  final double carb;
}

/// Macronutrient percentage split that totals 100%.
final class MacroPercentages {
  const MacroPercentages({
    required this.proteinPercent,
    required this.carbPercent,
    required this.fatPercent,
  });

  final double proteinPercent;
  final double carbPercent;
  final double fatPercent;
}

/// Result model with all calculated values.
final class GoalResult {
  const GoalResult({
    required this.bmr,
    required this.tdee,
    required this.targetCalories,
    required this.deficitOrSurplus,
    required this.paceKgPerWeek,
    required this.etaWeeks,
    required this.proteinGrams,
    required this.fatGrams,
    required this.carbGrams,
    required this.proteinPercent,
    required this.fatPercent,
    required this.carbPercent,
    required this.bmiCurrent,
    this.bmiTarget,
    this.warnings = const [],
  });

  final double bmr;
  final double tdee;
  final double targetCalories;

  /// Negative for a calorie deficit, positive for a surplus, 0 for maintain.
  final double deficitOrSurplus;
  final double paceKgPerWeek;

  /// Estimated weeks to target weight; 0 for maintain or missing target.
  final int etaWeeks;
  final int proteinGrams;
  final int fatGrams;
  final int carbGrams;
  final int proteinPercent;
  final int fatPercent;
  final int carbPercent;
  final double bmiCurrent;
  final double? bmiTarget;
  final List<GoalWarning> warnings;
}
