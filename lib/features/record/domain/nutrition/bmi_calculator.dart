// Ported from qtuwn/Calories-Tracking (https://github.com/qtuwn/Calories-Tracking),
// commit 2897c97. Copyright (c) 2026 qtuwn. MIT License.
//
// Adapted for Luminous: removed Flutter Material colors and Vietnamese labels;
// returns a typed [BmiCategory] for the presentation layer to render.

/// WHO adult BMI category thresholds.
enum BmiCategory { underweight, normal, overweight, obese }

/// Pure-Dart BMI utility. BMI = weight (kg) / height (m)^2.
abstract final class BmiCalculator {
  static const double underweightThreshold = 18.5;
  static const double overweightThreshold = 25.0;
  static const double obeseThreshold = 30.0;

  /// Calculates BMI from weight in kg and height in cm.
  ///
  /// Throws [ArgumentError] when height or weight is non-positive or
  /// non-finite.
  static double calculate({required double weightKg, required int heightCm}) {
    if (heightCm <= 0) {
      throw ArgumentError.value(
        heightCm,
        'heightCm',
        'Height must be greater than 0',
      );
    }
    return calculateFromMeters(weightKg: weightKg, heightM: heightCm / 100.0);
  }

  /// Calculates BMI from weight in kg and height in meters.
  ///
  /// Throws [ArgumentError] when height or weight is non-positive or
  /// non-finite.
  static double calculateFromMeters({
    required double weightKg,
    required double heightM,
  }) {
    if (!heightM.isFinite || heightM <= 0) {
      throw ArgumentError.value(
        heightM,
        'heightM',
        'Height must be finite and greater than 0',
      );
    }
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError.value(
        weightKg,
        'weightKg',
        'Weight must be finite and greater than 0',
      );
    }
    return weightKg / (heightM * heightM);
  }

  /// Categorizes a BMI value using WHO thresholds (18.5 / 25 / 30).
  ///
  /// Throws [ArgumentError] when [bmi] is non-finite or not positive.
  static BmiCategory category(double bmi) {
    if (!bmi.isFinite || bmi <= 0) {
      throw ArgumentError.value(
        bmi,
        'bmi',
        'BMI must be finite and greater than 0',
      );
    }
    if (bmi < underweightThreshold) return BmiCategory.underweight;
    if (bmi < overweightThreshold) return BmiCategory.normal;
    if (bmi < obeseThreshold) return BmiCategory.overweight;
    return BmiCategory.obese;
  }
}
