// Ported from qtuwn/Calories-Tracking (https://github.com/qtuwn/Calories-Tracking),
// commit 2897c97. Copyright (c) 2026 qtuwn. MIT License.
//
// Adapted for Luminous: pure-Dart Mifflin-St Jeor goal calculator with
// injected enums, validated inputs, typed warnings, and no Vietnamese strings
// or Flutter imports. Wellness estimates only; not medical advice.

import 'bmi_calculator.dart';
import 'goal_models.dart';
import 'macro_utils.dart';

/// Pure-Dart goal calculator with safety bounds and business logic for BMR,
/// TDEE, target calories, macros, BMI, and ETA.
///
/// Outputs are general wellness estimates and are not medical advice.
final class GoalCalculator {
  const GoalCalculator();

  /// Energy equivalent of one kilogram of body weight (kcal).
  static const double kcalPerKg = 7700.0;

  /// Daily calorie delta per 1 kg/week pace change (~1100 kcal/day).
  static const double kcalPerDayPerWeek = kcalPerKg / 7.0;

  // Deficit bounds (kcal/day).
  static const double minDeficitKcal = 300.0;
  static const double maxDeficitKcal = 1000.0;
  static const double preferredMinDeficitKcal = 500.0;
  static const double preferredMaxDeficitKcal = 750.0;

  // Surplus bounds (kcal/day).
  static const double minSurplusKcal = 150.0;
  static const double maxSurplusKcal = 600.0;
  static const double preferredMinSurplusKcal = 250.0;
  static const double preferredMaxSurplusKcal = 500.0;

  // Calorie floors and upper safety bounds.
  static const double minCaloriesFemale = 1200.0;
  static const double minCaloriesMale = 1500.0;
  static const double maxBulkingMultiplier = 2.2;
  static const double minBmrMultiplier = 1.1;
  static const double maxBulkingSurplusKcal = 700.0;

  // BMI health reference range used by the source app.
  static const double minHealthyBmi = 18.5;
  static const double maxHealthyBmi = 27.5;

  // Mifflin-St Jeor coefficients.
  static const double bmrWeightFactor = 10.0;
  static const double bmrHeightFactor = 6.25;
  static const double bmrAgeFactor = 5.0;
  static const double bmrMaleOffset = 5.0;
  static const double bmrFemaleOffset = -161.0;

  // Default paces (kg/week) when the caller does not specify one.
  static const double defaultLosePaceKgPerWeek = 0.5;
  static const double defaultGainPaceKgPerWeek = 0.25;
  static const double maintainPaceKgPerWeek = 0.0;

  // Macro targets.
  static const double proteinGramsPerKgLose = 2.0;
  static const double proteinGramsPerKgDefault = 1.8;
  static const double fatCalorieShareLose = 0.27;
  static const double fatCalorieShareDefault = 0.30;

  // Smallest weight difference considered meaningful for an ETA.
  static const double minWeightDifferenceKg = 0.1;

  // Tolerance before a calorie floor/ceiling is reported as a warning.
  static const double calorieClampToleranceKcal = 1.0;

  /// Calculates BMR using the Mifflin-St Jeor equation:
  /// - male: 10W + 6.25H - 5A + 5
  /// - female: 10W + 6.25H - 5A - 161
  ///
  /// Throws [ArgumentError] for non-positive or non-finite weight, or
  /// non-positive height/age.
  static double calculateBMR(BmrInputs inputs) {
    _requirePositiveFinite(inputs.weightKg, 'weightKg');
    _requirePositiveInt(inputs.heightCm, 'heightCm');
    _requirePositiveInt(inputs.age, 'age');
    final base =
        bmrWeightFactor * inputs.weightKg +
        bmrHeightFactor * inputs.heightCm -
        bmrAgeFactor * inputs.age;
    return inputs.gender == Gender.male
        ? base + bmrMaleOffset
        : base + bmrFemaleOffset;
  }

  /// Calculates TDEE as `BMR × activityMultiplier`.
  ///
  /// Throws [ArgumentError] for non-positive or non-finite inputs.
  static double calculateTDEE(double bmr, double activityMultiplier) {
    _requirePositiveFinite(bmr, 'bmr');
    _requirePositiveFinite(activityMultiplier, 'activityMultiplier');
    return bmr * activityMultiplier;
  }

  /// Safe default weekly pace (kg/week) for [goalType].
  static double getSafeDefaultPace(GoalType goalType) => switch (goalType) {
    GoalType.lose => defaultLosePaceKgPerWeek,
    GoalType.gain => defaultGainPaceKgPerWeek,
    GoalType.maintain => maintainPaceKgPerWeek,
  };

  /// Daily calorie delta from a weekly pace (negative for lose, positive for
  /// gain, zero for maintain or non-positive pace).
  ///
  /// Throws [ArgumentError] for a non-finite pace.
  static double calculateDailyDeltaKcal(
    double paceKgPerWeek,
    GoalType goalType,
  ) {
    if (!paceKgPerWeek.isFinite) {
      throw ArgumentError.value(
        paceKgPerWeek,
        'paceKgPerWeek',
        'Pace must be finite',
      );
    }
    if (goalType == GoalType.maintain || paceKgPerWeek <= 0) return 0.0;
    final dailyDelta = paceKgPerWeek * kcalPerDayPerWeek;
    return goalType == GoalType.lose ? -dailyDelta : dailyDelta;
  }

  /// Clamps a calorie delta to the safe deficit/surplus bounds for [goalType].
  ///
  /// Returns a negative value for a deficit, positive for a surplus, 0 for
  /// maintain.
  ///
  /// Throws [ArgumentError] for a non-finite delta.
  static double clampDeficitOrSurplus(double deltaKcal, GoalType goalType) {
    if (!deltaKcal.isFinite) {
      throw ArgumentError.value(deltaKcal, 'deltaKcal', 'Delta must be finite');
    }
    switch (goalType) {
      case GoalType.maintain:
        return 0.0;
      case GoalType.lose:
        final deficit = deltaKcal.abs();
        if (deficit < minDeficitKcal) return -minDeficitKcal;
        if (deficit > maxDeficitKcal) return -maxDeficitKcal;
        return -deficit;
      case GoalType.gain:
        final surplus = deltaKcal.abs();
        if (surplus < minSurplusKcal) return minSurplusKcal;
        if (surplus > maxSurplusKcal) return maxSurplusKcal;
        return surplus;
    }
  }

  /// Minimum safe calories: the larger of the gender floor and `1.1 × BMR`.
  static double calculateMinCalories(double bmr, Gender gender) {
    _requirePositiveFinite(bmr, 'bmr');
    final minByBmr = bmr * minBmrMultiplier;
    final minByGender = gender == Gender.male
        ? minCaloriesMale
        : minCaloriesFemale;
    return minByBmr > minByGender ? minByBmr : minByGender;
  }

  /// Maximum safe calories for bulking: the smaller of `2.2 × BMR` and
  /// `TDEE + 700 kcal`.
  static double calculateMaxCalories(double bmr, double tdee) {
    _requirePositiveFinite(bmr, 'bmr');
    _requirePositiveFinite(tdee, 'tdee');
    final maxByBmr = bmr * maxBulkingMultiplier;
    final maxByTdee = tdee + maxBulkingSurplusKcal;
    return maxByBmr < maxByTdee ? maxByBmr : maxByTdee;
  }

  /// Calculates target calories with safety bounds.
  static double calculateTargetCalories(
    double tdee,
    double deltaKcalPerDay,
    GoalType goalType,
    double bmr,
    Gender gender,
  ) {
    _requirePositiveFinite(tdee, 'tdee');
    _requireFinite(deltaKcalPerDay, 'deltaKcalPerDay');
    _requirePositiveFinite(bmr, 'bmr');

    final target = goalType == GoalType.maintain
        ? tdee
        : tdee + deltaKcalPerDay;

    final minCalories = calculateMinCalories(bmr, gender);
    if (target < minCalories) return minCalories;

    if (goalType == GoalType.gain) {
      final maxCalories = calculateMaxCalories(bmr, tdee);
      if (target > maxCalories) return maxCalories;
    }
    return target;
  }

  /// Calculates protein/fat/carb gram targets from [targetCalories],
  /// [weightKg], and [goalType].
  ///
  /// - Protein: 2.0 g/kg for lose, 1.8 g/kg otherwise.
  /// - Fat: 27% of calories for lose, 30% otherwise.
  /// - Carbs: remaining calories, clamped to zero.
  ///
  /// Throws [ArgumentError] for non-finite/negative calories or non-positive
  /// weight.
  static MacroGrams calculateMacros(
    double targetCalories,
    double weightKg,
    GoalType goalType,
  ) {
    if (!targetCalories.isFinite || targetCalories < 0) {
      throw ArgumentError.value(
        targetCalories,
        'targetCalories',
        'Target calories must be finite and non-negative',
      );
    }
    _requirePositiveFinite(weightKg, 'weightKg');

    final proteinGramsPerKg = goalType == GoalType.lose
        ? proteinGramsPerKgLose
        : proteinGramsPerKgDefault;
    final proteinGrams = weightKg * proteinGramsPerKg;
    final proteinKcal = proteinGrams * MacroUtils.kcalPerGramProtein;

    final fatShare = goalType == GoalType.lose
        ? fatCalorieShareLose
        : fatCalorieShareDefault;
    final fatKcal = targetCalories * fatShare;
    final fatGrams = fatKcal / MacroUtils.kcalPerGramFat;

    final remainingKcal = targetCalories - proteinKcal - fatKcal;
    final carbGrams = remainingKcal / MacroUtils.kcalPerGramCarb;

    return MacroGrams(
      protein: proteinGrams < 0 ? 0.0 : proteinGrams,
      fat: fatGrams < 0 ? 0.0 : fatGrams,
      carb: carbGrams < 0 ? 0.0 : carbGrams,
    );
  }

  /// Calculates BMI using the shared [BmiCalculator].
  static double calculateBMI(double weightKg, int heightCm) {
    return BmiCalculator.calculate(weightKg: weightKg, heightCm: heightCm);
  }

  /// Estimated weeks to reach [targetWeightKg] at [paceKgPerWeek].
  ///
  /// Returns 0 for maintain, missing target, non-positive pace, or a weight
  /// difference under 0.1 kg.
  static int calculateETAWeeks(
    double currentWeightKg,
    double? targetWeightKg,
    double paceKgPerWeek,
    GoalType goalType,
  ) {
    _requirePositiveFinite(currentWeightKg, 'currentWeightKg');
    if (targetWeightKg != null) {
      _requirePositiveFinite(targetWeightKg, 'targetWeightKg');
    }
    _requireFinite(paceKgPerWeek, 'paceKgPerWeek');

    if (goalType == GoalType.maintain ||
        targetWeightKg == null ||
        paceKgPerWeek <= 0) {
      return 0;
    }
    final weightDiff = (targetWeightKg - currentWeightKg).abs();
    if (weightDiff < minWeightDifferenceKg) return 0;
    return (weightDiff / paceKgPerWeek).ceil();
  }

  /// Main calculation: derives BMR/TDEE (unless overridden), clamps pace and
  /// target calories to safety bounds, and computes macros, percentages, BMI,
  /// ETA, and safety warnings.
  ///
  /// Throws [ArgumentError] for invalid inputs (non-positive/ non-finite
  /// weight or height, non-positive age, negative pace, invalid overrides).
  /// Wellness estimates only; not medical advice.
  static GoalResult calculate({
    required BmrInputs bmrInputs,
    required GoalInputs goalInputs,
    required double currentWeightKg,
    required int heightCm,
    double? targetWeightKg,
  }) {
    _requirePositiveFinite(currentWeightKg, 'currentWeightKg');
    _requirePositiveInt(heightCm, 'heightCm');
    if (targetWeightKg != null) {
      _requirePositiveFinite(targetWeightKg, 'targetWeightKg');
    }
    final paceOverride = goalInputs.paceKgPerWeek;
    if (paceOverride != null && (!paceOverride.isFinite || paceOverride < 0)) {
      throw ArgumentError.value(
        paceOverride,
        'paceKgPerWeek',
        'Pace must be finite and non-negative',
      );
    }

    final computedBmr = calculateBMR(bmrInputs);
    final bmr = goalInputs.bmr ?? computedBmr;
    _requirePositiveFinite(bmr, 'bmr');

    final computedTdee = calculateTDEE(
      bmr,
      goalInputs.activityLevel.multiplier,
    );
    final tdee = goalInputs.tdee ?? computedTdee;
    _requirePositiveFinite(tdee, 'tdee');

    final paceKgPerWeek =
        goalInputs.paceKgPerWeek ?? getSafeDefaultPace(goalInputs.goalType);

    final dailyDeltaKcal = calculateDailyDeltaKcal(
      paceKgPerWeek,
      goalInputs.goalType,
    );
    final clampedDelta = clampDeficitOrSurplus(
      dailyDeltaKcal,
      goalInputs.goalType,
    );

    final warnings = <GoalWarning>[];
    if (clampedDelta != dailyDeltaKcal) {
      warnings.add(GoalWarning.paceClamped);
    }

    final targetCalories = calculateTargetCalories(
      tdee,
      clampedDelta,
      goalInputs.goalType,
      bmr,
      goalInputs.gender,
    );

    final expectedTarget = goalInputs.goalType == GoalType.maintain
        ? tdee
        : tdee + clampedDelta;
    if ((targetCalories - expectedTarget).abs() > calorieClampToleranceKcal) {
      warnings.add(GoalWarning.targetCaloriesClamped);
    }

    final macros = calculateMacros(
      targetCalories,
      currentWeightKg,
      goalInputs.goalType,
    );

    final totalKcal =
        macros.protein * MacroUtils.kcalPerGramProtein +
        macros.fat * MacroUtils.kcalPerGramFat +
        macros.carb * MacroUtils.kcalPerGramCarb;
    final proteinPercent = totalKcal > 0
        ? ((macros.protein * MacroUtils.kcalPerGramProtein / totalKcal) * 100)
              .round()
        : 0;
    final fatPercent = totalKcal > 0
        ? ((macros.fat * MacroUtils.kcalPerGramFat / totalKcal) * 100).round()
        : 0;
    final carbPercent = totalKcal > 0
        ? ((macros.carb * MacroUtils.kcalPerGramCarb / totalKcal) * 100).round()
        : 0;

    final bmiCurrent = calculateBMI(currentWeightKg, heightCm);
    final bmiTarget = targetWeightKg != null
        ? calculateBMI(targetWeightKg, heightCm)
        : null;

    final etaWeeks = calculateETAWeeks(
      currentWeightKg,
      targetWeightKg,
      paceKgPerWeek,
      goalInputs.goalType,
    );

    return GoalResult(
      bmr: bmr,
      tdee: tdee,
      targetCalories: targetCalories,
      deficitOrSurplus: clampedDelta,
      paceKgPerWeek: paceKgPerWeek,
      etaWeeks: etaWeeks,
      proteinGrams: macros.protein.round(),
      fatGrams: macros.fat.round(),
      carbGrams: macros.carb.round(),
      proteinPercent: proteinPercent,
      fatPercent: fatPercent,
      carbPercent: carbPercent,
      bmiCurrent: bmiCurrent,
      bmiTarget: bmiTarget,
      warnings: List.unmodifiable(warnings),
    );
  }

  static void _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, '$name must be finite');
    }
  }

  static void _requirePositiveFinite(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(
        value,
        name,
        '$name must be finite and greater than 0',
      );
    }
  }

  static void _requirePositiveInt(int value, String name) {
    if (value <= 0) {
      throw ArgumentError.value(value, name, '$name must be greater than 0');
    }
  }
}
