import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/nutrition/goal_calculator.dart';
import 'package:luminous/features/record/domain/nutrition/goal_models.dart';

void main() {
  group('calculateBMR (Mifflin-St Jeor)', () {
    test('matches upstream male test vector', () {
      final bmr = GoalCalculator.calculateBMR(
        const BmrInputs(
          weightKg: 70,
          heightCm: 175,
          age: 30,
          gender: Gender.male,
        ),
      );
      expect(bmr, closeTo(1648.75, 0.01));
    });

    test('matches upstream female test vector', () {
      final bmr = GoalCalculator.calculateBMR(
        const BmrInputs(
          weightKg: 60,
          heightCm: 165,
          age: 25,
          gender: Gender.female,
        ),
      );
      expect(bmr, closeTo(1345.25, 0.01));
    });

    test('matches upstream young male and old female edge vectors', () {
      expect(
        GoalCalculator.calculateBMR(
          const BmrInputs(
            weightKg: 50,
            heightCm: 160,
            age: 18,
            gender: Gender.male,
          ),
        ),
        closeTo(1415.0, 0.01),
      );
      expect(
        GoalCalculator.calculateBMR(
          const BmrInputs(
            weightKg: 65,
            heightCm: 160,
            age: 80,
            gender: Gender.female,
          ),
        ),
        closeTo(1089.0, 0.01),
      );
    });

    test('rejects invalid inputs', () {
      BmrInputs inputs({
        double weightKg = 70,
        int heightCm = 175,
        int age = 30,
      }) => BmrInputs(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        gender: Gender.male,
      );

      expect(
        () => GoalCalculator.calculateBMR(inputs(weightKg: 0)),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateBMR(inputs(weightKg: -5)),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateBMR(inputs(weightKg: double.nan)),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateBMR(inputs(weightKg: double.infinity)),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateBMR(inputs(heightCm: 0)),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateBMR(inputs(age: 0)),
        throwsArgumentError,
      );
    });
  });

  group('calculateTDEE and activity multipliers', () {
    test('matches upstream TDEE vectors', () {
      expect(GoalCalculator.calculateTDEE(1500, 1.55), closeTo(2325.0, 0.01));
      expect(GoalCalculator.calculateTDEE(1500, 1.2), 1800.0);
      expect(GoalCalculator.calculateTDEE(1500, 1.9), 2850.0);
    });

    test('exposes standard activity multipliers', () {
      expect(ActivityLevel.sedentary.multiplier, 1.2);
      expect(ActivityLevel.lightlyActive.multiplier, 1.375);
      expect(ActivityLevel.moderatelyActive.multiplier, 1.55);
      expect(ActivityLevel.veryActive.multiplier, 1.725);
      expect(ActivityLevel.extraActive.multiplier, 1.9);
    });

    test('rejects invalid inputs', () {
      expect(() => GoalCalculator.calculateTDEE(0, 1.2), throwsArgumentError);
      expect(() => GoalCalculator.calculateTDEE(1500, 0), throwsArgumentError);
      expect(
        () => GoalCalculator.calculateTDEE(double.nan, 1.2),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateTDEE(1500, double.infinity),
        throwsArgumentError,
      );
    });
  });

  group('pace and daily delta', () {
    test('returns safe default paces', () {
      expect(GoalCalculator.getSafeDefaultPace(GoalType.lose), 0.5);
      expect(GoalCalculator.getSafeDefaultPace(GoalType.gain), 0.25);
      expect(GoalCalculator.getSafeDefaultPace(GoalType.maintain), 0.0);
    });

    test('matches upstream daily delta vectors', () {
      expect(
        GoalCalculator.calculateDailyDeltaKcal(0.5, GoalType.lose),
        closeTo(-550, 0.01),
      );
      expect(
        GoalCalculator.calculateDailyDeltaKcal(0.5, GoalType.gain),
        closeTo(550, 0.01),
      );
      expect(
        GoalCalculator.calculateDailyDeltaKcal(1.0, GoalType.lose),
        closeTo(-1100, 0.01),
      );
    });

    test('maintain and non-positive pace produce zero delta', () {
      expect(
        GoalCalculator.calculateDailyDeltaKcal(0.5, GoalType.maintain),
        0.0,
      );
      expect(GoalCalculator.calculateDailyDeltaKcal(0, GoalType.lose), 0.0);
      expect(GoalCalculator.calculateDailyDeltaKcal(-1, GoalType.gain), 0.0);
      expect(
        () => GoalCalculator.calculateDailyDeltaKcal(double.nan, GoalType.lose),
        throwsArgumentError,
      );
    });
  });

  group('clampDeficitOrSurplus', () {
    test('clamps deficits to 300..1000 kcal/day (negative)', () {
      expect(GoalCalculator.clampDeficitOrSurplus(-100, GoalType.lose), -300);
      expect(GoalCalculator.clampDeficitOrSurplus(-500, GoalType.lose), -500);
      expect(GoalCalculator.clampDeficitOrSurplus(-2000, GoalType.lose), -1000);
      expect(GoalCalculator.clampDeficitOrSurplus(550, GoalType.lose), -550);
    });

    test('clamps surpluses to 150..600 kcal/day (positive)', () {
      expect(GoalCalculator.clampDeficitOrSurplus(50, GoalType.gain), 150);
      expect(GoalCalculator.clampDeficitOrSurplus(300, GoalType.gain), 300);
      expect(GoalCalculator.clampDeficitOrSurplus(2000, GoalType.gain), 600);
    });

    test('maintain always returns zero and non-finite throws', () {
      expect(
        GoalCalculator.clampDeficitOrSurplus(-800, GoalType.maintain),
        0.0,
      );
      expect(GoalCalculator.clampDeficitOrSurplus(800, GoalType.maintain), 0.0);
      expect(
        () => GoalCalculator.clampDeficitOrSurplus(double.nan, GoalType.lose),
        throwsArgumentError,
      );
    });
  });

  group('calorie floors and ceilings', () {
    test('minimum calories is max(gender floor, 1.1 x BMR)', () {
      expect(GoalCalculator.calculateMinCalories(1000, Gender.female), 1200);
      expect(GoalCalculator.calculateMinCalories(1000, Gender.male), 1500);
      expect(
        GoalCalculator.calculateMinCalories(1500, Gender.female),
        closeTo(1650, 1e-9),
      );
      expect(
        GoalCalculator.calculateMinCalories(1400, Gender.male),
        closeTo(1540, 1e-9),
      );
    });

    test('maximum bulking calories is min(2.2 x BMR, TDEE + 700)', () {
      expect(
        GoalCalculator.calculateMaxCalories(1000, 2000),
        closeTo(2200, 1e-9),
      );
      expect(
        GoalCalculator.calculateMaxCalories(1780, 2759),
        closeTo(3459, 1e-9),
      );
    });

    test('target calories applies floors and gain ceiling', () {
      expect(
        GoalCalculator.calculateTargetCalories(
          2000,
          0,
          GoalType.maintain,
          1000,
          Gender.female,
        ),
        2000,
      );
      expect(
        GoalCalculator.calculateTargetCalories(
          2000,
          -500,
          GoalType.lose,
          1000,
          Gender.female,
        ),
        1500,
      );
      expect(
        GoalCalculator.calculateTargetCalories(
          2000,
          500,
          GoalType.gain,
          1500,
          Gender.female,
        ),
        2500,
      );
      expect(
        GoalCalculator.calculateTargetCalories(
          2000,
          -1000,
          GoalType.lose,
          1000,
          Gender.female,
        ),
        1200,
      );
      expect(
        GoalCalculator.calculateTargetCalories(
          2000,
          1000,
          GoalType.gain,
          1500,
          Gender.female,
        ),
        2700,
      );
    });

    test('rejects invalid inputs', () {
      expect(
        () => GoalCalculator.calculateMinCalories(0, Gender.female),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateMaxCalories(0, 2000),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateTargetCalories(
          0,
          0,
          GoalType.maintain,
          1000,
          Gender.female,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateTargetCalories(
          2000,
          double.nan,
          GoalType.lose,
          1000,
          Gender.female,
        ),
        throwsArgumentError,
      );
    });
  });

  group('macros', () {
    test('lose goal uses 2.0 g/kg protein, 27% fat, remaining carbs', () {
      final macros = GoalCalculator.calculateMacros(2000, 80, GoalType.lose);
      expect(macros.protein, closeTo(160, 1e-9));
      expect(macros.fat, closeTo(60, 1e-9));
      expect(macros.carb, closeTo(205, 1e-9));
    });

    test('gain and maintain use 1.8 g/kg protein, 30% fat', () {
      final gain = GoalCalculator.calculateMacros(2500, 80, GoalType.gain);
      expect(gain.protein, closeTo(144, 1e-9));
      expect(gain.fat, closeTo(2500 * 0.30 / 9, 1e-9));
      expect(gain.carb, closeTo((2500 - 144 * 4 - 750) / 4, 1e-9));

      final maintain = GoalCalculator.calculateMacros(
        2000,
        60,
        GoalType.maintain,
      );
      expect(maintain.protein, closeTo(108, 1e-9));
      expect(maintain.fat, closeTo(600 / 9, 1e-9));
    });

    test('low weight edge vector produces valid positive targets', () {
      final macros = GoalCalculator.calculateMacros(1200, 40, GoalType.lose);
      expect(macros.protein, closeTo(80, 1e-9));
      expect(macros.fat, closeTo(36, 1e-9));
      expect(macros.carb, closeTo(139, 1e-9));
    });

    test('carbs clamp to zero when protein and fat exceed target calories', () {
      final macros = GoalCalculator.calculateMacros(1000, 150, GoalType.lose);
      expect(macros.protein, closeTo(300, 1e-9));
      expect(macros.fat, closeTo(30, 1e-9));
      expect(macros.carb, 0.0);
    });

    test('rejects invalid inputs', () {
      expect(
        () => GoalCalculator.calculateMacros(-1, 70, GoalType.lose),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateMacros(double.nan, 70, GoalType.lose),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateMacros(2000, 0, GoalType.lose),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateMacros(
          2000,
          double.infinity,
          GoalType.lose,
        ),
        throwsArgumentError,
      );
    });
  });

  group('BMI and ETA', () {
    test('BMI delegates to BmiCalculator', () {
      expect(GoalCalculator.calculateBMI(70, 175), closeTo(22.86, 0.01));
      expect(GoalCalculator.calculateBMI(40, 160), closeTo(15.625, 0.01));
      expect(GoalCalculator.calculateBMI(120, 180), closeTo(37.04, 0.01));
    });

    test('ETA weeks rounds up and handles neutral cases', () {
      expect(GoalCalculator.calculateETAWeeks(80, 70, 0.5, GoalType.lose), 20);
      expect(GoalCalculator.calculateETAWeeks(60, 70, 0.5, GoalType.gain), 20);
      expect(GoalCalculator.calculateETAWeeks(80, 70, 0.3, GoalType.lose), 34);
      expect(
        GoalCalculator.calculateETAWeeks(70, 70.05, 0.5, GoalType.lose),
        0,
      );
      expect(GoalCalculator.calculateETAWeeks(80, null, 0.5, GoalType.lose), 0);
      expect(GoalCalculator.calculateETAWeeks(80, 70, 0, GoalType.lose), 0);
      expect(
        GoalCalculator.calculateETAWeeks(80, 70, 0.5, GoalType.maintain),
        0,
      );
    });

    test('rejects invalid ETA inputs', () {
      expect(
        () => GoalCalculator.calculateETAWeeks(0, 70, 0.5, GoalType.lose),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculateETAWeeks(80, 0, 0.5, GoalType.lose),
        throwsArgumentError,
      );
      expect(
        () =>
            GoalCalculator.calculateETAWeeks(80, 70, double.nan, GoalType.lose),
        throwsArgumentError,
      );
    });
  });

  group('calculate (high level)', () {
    test('male moderately-active lose plan computes all fields', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          gender: Gender.male,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.lose,
          gender: Gender.male,
          activityLevel: ActivityLevel.moderatelyActive,
        ),
        currentWeightKg: 80,
        heightCm: 180,
        targetWeightKg: 70,
      );

      expect(result.bmr, closeTo(1780, 0.01));
      expect(result.tdee, closeTo(2759, 0.01));
      expect(result.paceKgPerWeek, 0.5);
      expect(result.deficitOrSurplus, closeTo(-550, 0.01));
      expect(result.targetCalories, closeTo(2209, 0.01));
      expect(result.proteinGrams, 160);
      expect(result.fatGrams, 66);
      expect(result.carbGrams, 243);
      expect(result.proteinPercent, 29);
      expect(result.fatPercent, 27);
      expect(result.carbPercent, 44);
      expect(result.bmiCurrent, closeTo(24.69, 0.01));
      expect(result.bmiTarget, closeTo(21.60, 0.01));
      expect(result.etaWeeks, 20);
      expect(result.warnings, isEmpty);
    });

    test('high deficit triggers pace and target-calorie warnings', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          gender: Gender.male,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.lose,
          gender: Gender.male,
          activityLevel: ActivityLevel.moderatelyActive,
          paceKgPerWeek: 2.0,
        ),
        currentWeightKg: 80,
        heightCm: 180,
      );

      expect(result.deficitOrSurplus, -1000);
      expect(result.targetCalories, closeTo(1780 * 1.1, 0.01));
      expect(result.warnings, [
        GoalWarning.paceClamped,
        GoalWarning.targetCaloriesClamped,
      ]);
      expect(result.bmiTarget, isNull);
      expect(result.etaWeeks, 0);
    });

    test('very slow lose pace triggers only pace warning', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 80,
          heightCm: 180,
          age: 30,
          gender: Gender.male,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.lose,
          gender: Gender.male,
          activityLevel: ActivityLevel.moderatelyActive,
          paceKgPerWeek: 0.1,
        ),
        currentWeightKg: 80,
        heightCm: 180,
      );

      expect(result.deficitOrSurplus, -300);
      expect(result.targetCalories, closeTo(2759 - 300, 0.01));
      expect(result.warnings, [GoalWarning.paceClamped]);
    });

    test('low weight female hits the calorie floor and reports a warning', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 40,
          heightCm: 150,
          age: 25,
          gender: Gender.female,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.lose,
          gender: Gender.female,
        ),
        currentWeightKg: 40,
        heightCm: 150,
      );

      expect(result.bmr, closeTo(1051.5, 0.01));
      expect(result.targetCalories, 1200);
      expect(result.proteinGrams, 80);
      expect(result.fatGrams, 36);
      expect(result.carbGrams, 139);
      expect(result.bmiCurrent, closeTo(17.78, 0.01));
      expect(result.warnings, [GoalWarning.targetCaloriesClamped]);
      expect(result.etaWeeks, 0);
    });

    test('maintain goal keeps TDEE, zero delta, and no warnings', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 60,
          heightCm: 165,
          age: 25,
          gender: Gender.female,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.maintain,
          gender: Gender.female,
          activityLevel: ActivityLevel.lightlyActive,
        ),
        currentWeightKg: 60,
        heightCm: 165,
        targetWeightKg: 55,
      );

      expect(result.tdee, closeTo(1345.25 * 1.375, 0.01));
      expect(result.targetCalories, closeTo(1345.25 * 1.375, 0.01));
      expect(result.deficitOrSurplus, 0);
      expect(result.paceKgPerWeek, 0);
      expect(result.etaWeeks, 0);
      expect(result.warnings, isEmpty);
      expect(result.bmiTarget, closeTo(55 / (1.65 * 1.65), 0.01));
    });

    test('gain goal uses default gain pace and surplus', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 70,
          heightCm: 175,
          age: 30,
          gender: Gender.male,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.gain,
          gender: Gender.male,
        ),
        currentWeightKg: 70,
        heightCm: 175,
        targetWeightKg: 75,
      );

      expect(result.bmr, closeTo(1648.75, 0.01));
      expect(result.tdee, closeTo(1648.75 * 1.2, 0.01));
      expect(result.paceKgPerWeek, 0.25);
      expect(result.deficitOrSurplus, closeTo(275, 0.01));
      expect(result.targetCalories, closeTo(1648.75 * 1.2 + 275, 0.01));
      expect(result.etaWeeks, 20);
      expect(result.warnings, isEmpty);
    });

    test('honours explicit BMR/TDEE overrides', () {
      final result = GoalCalculator.calculate(
        bmrInputs: const BmrInputs(
          weightKg: 60,
          heightCm: 165,
          age: 25,
          gender: Gender.female,
        ),
        goalInputs: const GoalInputs(
          goalType: GoalType.maintain,
          gender: Gender.female,
          bmr: 1500,
          tdee: 2000,
        ),
        currentWeightKg: 60,
        heightCm: 165,
      );

      expect(result.bmr, 1500);
      expect(result.tdee, 2000);
      expect(result.targetCalories, 2000);
      expect(result.warnings, isEmpty);
    });

    test('rejects invalid inputs', () {
      const validBmr = BmrInputs(
        weightKg: 70,
        heightCm: 175,
        age: 30,
        gender: Gender.male,
      );
      const validGoal = GoalInputs(
        goalType: GoalType.lose,
        gender: Gender.male,
      );

      expect(
        () => GoalCalculator.calculate(
          bmrInputs: const BmrInputs(
            weightKg: 0,
            heightCm: 175,
            age: 30,
            gender: Gender.male,
          ),
          goalInputs: validGoal,
          currentWeightKg: 70,
          heightCm: 175,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: validGoal,
          currentWeightKg: 0,
          heightCm: 175,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: validGoal,
          currentWeightKg: 70,
          heightCm: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: validGoal,
          currentWeightKg: 70,
          heightCm: 175,
          targetWeightKg: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: const GoalInputs(
            goalType: GoalType.lose,
            gender: Gender.male,
            paceKgPerWeek: -0.5,
          ),
          currentWeightKg: 70,
          heightCm: 175,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: const GoalInputs(
            goalType: GoalType.lose,
            gender: Gender.male,
            paceKgPerWeek: double.nan,
          ),
          currentWeightKg: 70,
          heightCm: 175,
        ),
        throwsArgumentError,
      );
      expect(
        () => GoalCalculator.calculate(
          bmrInputs: validBmr,
          goalInputs: const GoalInputs(
            goalType: GoalType.lose,
            gender: Gender.male,
            tdee: -100,
          ),
          currentWeightKg: 70,
          heightCm: 175,
        ),
        throwsArgumentError,
      );
    });
  });
}
