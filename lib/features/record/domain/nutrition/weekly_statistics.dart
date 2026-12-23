// Ported from ahkurdev/Calories (Caloris) (MIT License).
// Source: lib/features/recommendations/services/health_statistics_service.dart,
//         lib/features/recommendations/domain/health_statistics.dart
// Commit: 847682b (https://github.com/ahkurdev/Calories/commit/847682b)
// Copyright (c) 2026 Ahmad Kurniawan
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: Caloris FoodLog/WaterLog/ActivityLog/WeightLog replaced
// with lightweight DTOs so the weekly/daily statistics rules stay pure Dart and
// independent of Supabase/Firebase models.

import 'dart:math' as math;

/// One food log row used by the statistics calculator.
class NutritionFoodEntry {
  const NutritionFoodEntry({
    required this.foodName,
    required this.calories,
    required this.loggedAt,
  });

  final String foodName;
  final double calories;
  final DateTime loggedAt;
}

class NutritionWaterEntry {
  const NutritionWaterEntry({required this.amountMl, required this.loggedAt});

  final int amountMl;
  final DateTime loggedAt;
}

class NutritionActivityEntry {
  const NutritionActivityEntry({
    required this.durationMinutes,
    required this.loggedAt,
    this.estimatedCalories,
  });

  final int durationMinutes;
  final DateTime loggedAt;
  final double? estimatedCalories;
}

class NutritionWeightEntry {
  const NutritionWeightEntry({required this.weightKg, required this.loggedAt});

  final double weightKg;
  final DateTime loggedAt;
}

class DailyHealthStatistics {
  const DailyHealthStatistics({
    required this.day,
    required this.targetCalories,
    required this.consumedCalories,
    required this.waterMl,
    required this.waterTargetMl,
    required this.activityMinutes,
    required this.estimatedActivityCalories,
  });

  final DateTime day;
  final int targetCalories;
  final int consumedCalories;
  final int waterMl;
  final int waterTargetMl;
  final int activityMinutes;
  final int estimatedActivityCalories;

  int get remainingCalories => math.max(0, targetCalories - consumedCalories);
  int get overTargetCalories => math.max(0, consumedCalories - targetCalories);

  Map<String, Object?> toAiJson() => <String, Object?>{
    'date': _date(day),
    'targetCalories': targetCalories,
    'consumedCalories': consumedCalories,
    'remainingCalories': remainingCalories,
    'overTargetCalories': overTargetCalories,
    'waterMl': waterMl,
    'waterTargetMl': waterTargetMl,
    'activityMinutes': activityMinutes,
    'estimatedActivityCalories': estimatedActivityCalories,
  };
}

class WeeklyHealthStatistics {
  const WeeklyHealthStatistics({
    required this.start,
    required this.endExclusive,
    required this.targetCalories,
    required this.averageCaloriesOnTrackedDays,
    required this.calorieTrackingDays,
    required this.averageWaterOnTrackedDays,
    required this.waterTrackingDays,
    required this.totalActivityMinutes,
    required this.activeDays,
    required this.frequentFoods,
    this.weightChangeKg,
  });

  final DateTime start;
  final DateTime endExclusive;
  final int targetCalories;

  /// Averaged only over days that actually have a food log entry; missing
  /// days are never counted as zero.
  final int averageCaloriesOnTrackedDays;
  final int calorieTrackingDays;
  final int averageWaterOnTrackedDays;
  final int waterTrackingDays;
  final int totalActivityMinutes;
  final int activeDays;
  final double? weightChangeKg;
  final List<String> frequentFoods;

  int get periodDays => endExclusive.difference(start).inDays;

  Map<String, Object?> toAiJson() => <String, Object?>{
    'periodStart': _date(start),
    'periodEndInclusive': _date(endExclusive.subtract(const Duration(days: 1))),
    'periodDays': periodDays,
    'targetDailyCalories': targetCalories,
    'averageCaloriesOnTrackedDays': averageCaloriesOnTrackedDays,
    'calorieTrackingDays': calorieTrackingDays,
    'averageWaterMlOnTrackedDays': averageWaterOnTrackedDays,
    'waterTrackingDays': waterTrackingDays,
    'totalActivityMinutes': totalActivityMinutes,
    'activeDays': activeDays,
    'weightChangeKg': weightChangeKg,
    'frequentFoods': frequentFoods,
  };
}

/// Pure-Dart port of Caloris' daily/weekly health statistics rules.
class HealthStatisticsCalculator {
  const HealthStatisticsCalculator();

  DailyHealthStatistics daily({
    required DateTime day,
    required int targetCalories,
    required int waterTargetMl,
    required Iterable<NutritionFoodEntry> foods,
    required Iterable<NutritionWaterEntry> water,
    required Iterable<NutritionActivityEntry> activities,
  }) {
    final start = _day(day);
    final end = start.add(const Duration(days: 1));
    final dailyFoods = foods.where(
      (item) => _inside(item.loggedAt, start, end),
    );
    final dailyWater = water.where(
      (item) => _inside(item.loggedAt, start, end),
    );
    final dailyActivities = activities.where(
      (item) => _inside(item.loggedAt, start, end),
    );
    return DailyHealthStatistics(
      day: start,
      targetCalories: targetCalories,
      consumedCalories: dailyFoods
          .fold<double>(0, (sum, item) => sum + item.calories)
          .round(),
      waterMl: dailyWater.fold<int>(0, (sum, item) => sum + item.amountMl),
      waterTargetMl: waterTargetMl,
      activityMinutes: dailyActivities.fold<int>(
        0,
        (sum, item) => sum + item.durationMinutes,
      ),
      estimatedActivityCalories: dailyActivities
          .fold<double>(0, (sum, item) => sum + (item.estimatedCalories ?? 0))
          .round(),
    );
  }

  WeeklyHealthStatistics weekly({
    required DateTime start,
    required DateTime endExclusive,
    required int targetCalories,
    required Iterable<NutritionFoodEntry> foods,
    required Iterable<NutritionWaterEntry> water,
    required Iterable<NutritionActivityEntry> activities,
    required Iterable<NutritionWeightEntry> weights,
  }) {
    final rangeStart = _day(start);
    final rangeEnd = _day(endExclusive);
    if (!rangeEnd.isAfter(rangeStart)) {
      throw ArgumentError('End of period must be after its start.');
    }
    final rangeFoods = foods
        .where((item) => _inside(item.loggedAt, rangeStart, rangeEnd))
        .toList(growable: false);
    final rangeWater = water
        .where((item) => _inside(item.loggedAt, rangeStart, rangeEnd))
        .toList(growable: false);
    final rangeActivities = activities
        .where((item) => _inside(item.loggedAt, rangeStart, rangeEnd))
        .toList(growable: false);
    final rangeWeights =
        weights
            .where((item) => _inside(item.loggedAt, rangeStart, rangeEnd))
            .toList()
          ..sort((a, b) => a.loggedAt.compareTo(b.loggedAt));

    final caloriesByDay = <DateTime, double>{};
    final foodCounts = <String, int>{};
    for (final food in rangeFoods) {
      caloriesByDay.update(
        _day(food.loggedAt),
        (value) => value + food.calories,
        ifAbsent: () => food.calories,
      );
      final name = food.foodName.trim();
      if (name.isNotEmpty) {
        foodCounts.update(name, (value) => value + 1, ifAbsent: () => 1);
      }
    }
    final waterByDay = <DateTime, int>{};
    for (final item in rangeWater) {
      waterByDay.update(
        _day(item.loggedAt),
        (value) => value + item.amountMl,
        ifAbsent: () => item.amountMl,
      );
    }
    final activeDays = rangeActivities
        .map((item) => _day(item.loggedAt))
        .toSet();
    final frequent = foodCounts.keys.toList()
      ..sort((a, b) {
        final byCount = (foodCounts[b] ?? 0).compareTo(foodCounts[a] ?? 0);
        return byCount != 0 ? byCount : a.compareTo(b);
      });

    return WeeklyHealthStatistics(
      start: rangeStart,
      endExclusive: rangeEnd,
      targetCalories: targetCalories,
      averageCaloriesOnTrackedDays: _average(caloriesByDay.values),
      calorieTrackingDays: caloriesByDay.length,
      averageWaterOnTrackedDays: _average(waterByDay.values),
      waterTrackingDays: waterByDay.length,
      totalActivityMinutes: rangeActivities.fold<int>(
        0,
        (sum, item) => sum + item.durationMinutes,
      ),
      activeDays: activeDays.length,
      weightChangeKg: rangeWeights.length < 2
          ? null
          : rangeWeights.last.weightKg - rangeWeights.first.weightKg,
      frequentFoods: frequent.take(5).toList(growable: false),
    );
  }

  static int _average(Iterable<num> values) {
    if (values.isEmpty) return 0;
    return (values.fold<double>(0, (sum, value) => sum + value) / values.length)
        .round();
  }

  static DateTime _day(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static bool _inside(DateTime value, DateTime start, DateTime end) {
    final local = value.toLocal();
    return !local.isBefore(start) && local.isBefore(end);
  }
}

String _date(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';
