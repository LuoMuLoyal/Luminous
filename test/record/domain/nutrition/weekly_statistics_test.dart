import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/nutrition/weekly_statistics.dart';

NutritionFoodEntry _food(String name, double calories, DateTime loggedAt) {
  return NutritionFoodEntry(
    foodName: name,
    calories: calories,
    loggedAt: loggedAt,
  );
}

NutritionWaterEntry _water(int amount, DateTime loggedAt) {
  return NutritionWaterEntry(amountMl: amount, loggedAt: loggedAt);
}

NutritionActivityEntry _activity(
  int minutes,
  DateTime loggedAt, {
  double? estimatedCalories,
}) {
  return NutritionActivityEntry(
    durationMinutes: minutes,
    loggedAt: loggedAt,
    estimatedCalories: estimatedCalories,
  );
}

NutritionWeightEntry _weight(double kg, DateTime loggedAt) {
  return NutritionWeightEntry(weightKg: kg, loggedAt: loggedAt);
}

void main() {
  const calculator = HealthStatisticsCalculator();

  test('daily statistics sum only entries inside the local day', () {
    final stats = calculator.daily(
      day: DateTime(2026, 9, 1),
      targetCalories: 1900,
      waterTargetMl: 2000,
      foods: [
        _food('Nasi', 450, DateTime(2026, 9, 1, 12)),
        _food('Ayam', 300, DateTime(2026, 9, 1, 12, 15)),
        _food('Late', 999, DateTime(2026, 9, 2)),
      ],
      water: [
        _water(500, DateTime(2026, 9, 1, 9)),
        _water(750, DateTime(2026, 9, 1, 15)),
      ],
      activities: [
        _activity(20, DateTime(2026, 9, 1, 17), estimatedCalories: 120.4),
      ],
    );

    expect(stats.consumedCalories, 750);
    expect(stats.remainingCalories, 1150);
    expect(stats.overTargetCalories, 0);
    expect(stats.waterMl, 1250);
    expect(stats.activityMinutes, 20);
    expect(stats.estimatedActivityCalories, 120);
    expect(stats.toAiJson()['date'], '2026-09-01');
    expect(stats.toAiJson().containsKey('email'), isFalse);
  });

  test('daily statistics report over-target calories', () {
    final stats = calculator.daily(
      day: DateTime(2026, 9, 1),
      targetCalories: 500,
      waterTargetMl: 2000,
      foods: [_food('Nasi', 800, DateTime(2026, 9, 1, 12))],
      water: const [],
      activities: const [],
    );
    expect(stats.remainingCalories, 0);
    expect(stats.overTargetCalories, 300);
  });

  test('weekly statistics use tracked-day averages and weight chronology', () {
    final stats = calculator.weekly(
      start: DateTime(2026, 8, 26),
      endExclusive: DateTime(2026, 9, 2),
      targetCalories: 1900,
      foods: [
        _food('Nasi', 1000, DateTime(2026, 8, 26, 12)),
        _food('Nasi', 1400, DateTime(2026, 8, 27, 12)),
        _food('Ikan', 400, DateTime(2026, 8, 27, 18)),
        _food('Outside', 5000, DateTime(2026, 9, 2)),
      ],
      water: [
        _water(1000, DateTime(2026, 8, 26, 10)),
        _water(2000, DateTime(2026, 8, 27, 10)),
      ],
      activities: [
        _activity(20, DateTime(2026, 8, 26, 17)),
        _activity(30, DateTime(2026, 8, 28, 17)),
      ],
      weights: [
        _weight(74.4, DateTime(2026, 9, 1, 7)),
        _weight(75, DateTime(2026, 8, 26, 7)),
      ],
    );

    expect(stats.averageCaloriesOnTrackedDays, 1400);
    expect(stats.calorieTrackingDays, 2);
    expect(stats.averageWaterOnTrackedDays, 1500);
    expect(stats.waterTrackingDays, 2);
    expect(stats.activeDays, 2);
    expect(stats.totalActivityMinutes, 50);
    expect(stats.weightChangeKg, closeTo(-0.6, 0.001));
    expect(stats.frequentFoods.first, 'Nasi');
    expect(stats.periodDays, 7);
    expect(stats.toAiJson()['periodEndInclusive'], '2026-09-01');
  });

  test('weekly statistics handle empty inputs and tie-break food names', () {
    final stats = calculator.weekly(
      start: DateTime(2026, 8, 26),
      endExclusive: DateTime(2026, 9, 2),
      targetCalories: 1900,
      foods: [
        _food('Beans', 100, DateTime(2026, 8, 26)),
        _food('Apple', 100, DateTime(2026, 8, 27)),
        _food('  ', 100, DateTime(2026, 8, 27)),
      ],
      water: const [],
      activities: const [],
      weights: [_weight(70, DateTime(2026, 8, 26))],
    );

    expect(stats.averageCaloriesOnTrackedDays, 150);
    expect(stats.calorieTrackingDays, 2);
    expect(stats.averageWaterOnTrackedDays, 0);
    expect(stats.activeDays, 0);
    expect(stats.weightChangeKg, isNull);
    expect(stats.frequentFoods, ['Apple', 'Beans']);
  });

  test(
    'weekly statistics cap frequent foods at five and reject empty range',
    () {
      final foods = <NutritionFoodEntry>[
        for (var i = 0; i < 7; i++)
          _food('Food $i', 100, DateTime(2026, 8, 26 + i)),
      ];
      final stats = calculator.weekly(
        start: DateTime(2026, 8, 26),
        endExclusive: DateTime(2026, 9, 2),
        targetCalories: 1900,
        foods: foods,
        water: const [],
        activities: const [],
        weights: const [],
      );
      expect(stats.frequentFoods, hasLength(5));
      expect(
        () => calculator.weekly(
          start: DateTime(2026, 9, 2),
          endExclusive: DateTime(2026, 9, 2),
          targetCalories: 1900,
          foods: const [],
          water: const [],
          activities: const [],
          weights: const [],
        ),
        throwsArgumentError,
      );
    },
  );
}
