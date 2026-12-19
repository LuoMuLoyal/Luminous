// Ported from qtuwn/Calories-Tracking (https://github.com/qtuwn/Calories-Tracking),
// commit 2897c97. Copyright (c) 2026 qtuwn. MIT License.
//
// Adapted for Luminous: returns typed [MacroPercentages] / [MacroGrams]
// instead of string-keyed maps, and scales protein/carb proportionally when
// their sum already exceeds 100% so normalization always totals exactly 100%.

import 'goal_models.dart';

/// Helpers for macro percentage normalization, validation, and gram targets.
abstract final class MacroUtils {
  static const double minPercent = 0.0;
  static const double maxPercent = 100.0;
  static const double fullPercent = 100.0;
  static const double decimalScale = 10.0;
  static const double validationTolerancePercent = 1.0;

  static const double defaultProteinPercent = 20.0;
  static const double defaultCarbPercent = 50.0;
  static const double defaultFatPercent = 30.0;

  static const double kcalPerGramProtein = 4.0;
  static const double kcalPerGramCarb = 4.0;
  static const double kcalPerGramFat = 9.0;

  /// Normalizes macro percentages so they total exactly 100%.
  ///
  /// Strategy:
  /// 1. Clamp finite values between 0 and 100 and round to 1 decimal place.
  /// 2. If protein + carb already exceed 100, scale both proportionally and
  ///    give fat 0% (upstream's "fat absorbs remainder" rule would otherwise
  ///    clamp fat to 0 and leave the total above 100%).
  /// 3. Otherwise force fat to absorb rounding error so the total is exactly
  ///    100%.
  ///
  /// Throws [ArgumentError] for non-finite inputs.
  static MacroPercentages normalizeMacros({
    required double proteinPercent,
    required double carbPercent,
    required double fatPercent,
  }) {
    if (!proteinPercent.isFinite ||
        !carbPercent.isFinite ||
        !fatPercent.isFinite) {
      throw ArgumentError('Macro percentages must be finite numbers');
    }

    var protein = _roundToTenth(proteinPercent.clamp(minPercent, maxPercent));
    var carb = _roundToTenth(carbPercent.clamp(minPercent, maxPercent));

    if (protein + carb > fullPercent) {
      final total = protein + carb;
      protein = _roundToTenth(protein * fullPercent / total);
      carb = _roundToTenth(fullPercent - protein);
      return MacroPercentages(
        proteinPercent: protein,
        carbPercent: carb,
        fatPercent: minPercent,
      );
    }

    final fat = _roundToTenth(
      (fullPercent - protein - carb).clamp(minPercent, maxPercent),
    );
    return MacroPercentages(
      proteinPercent: protein,
      carbPercent: carb,
      fatPercent: fat,
    );
  }

  /// Whether macros are finite, non-negative, and total 100% within ±1%.
  static bool isValidMacros({
    required double proteinPercent,
    required double carbPercent,
    required double fatPercent,
  }) {
    if (!proteinPercent.isFinite ||
        !carbPercent.isFinite ||
        !fatPercent.isFinite) {
      return false;
    }
    if (proteinPercent < 0 || carbPercent < 0 || fatPercent < 0) return false;
    final total = proteinPercent + carbPercent + fatPercent;
    return (total - fullPercent).abs() <= validationTolerancePercent;
  }

  /// Raw sum of the three macro percentages.
  static double getMacroTotal({
    required double proteinPercent,
    required double carbPercent,
    required double fatPercent,
  }) {
    return proteinPercent + carbPercent + fatPercent;
  }

  /// Converts a calorie target and percentage split into gram targets.
  ///
  /// Percentages are normalized first so the split totals exactly 100%.
  /// Throws [ArgumentError] for non-finite/negative percentages or a
  /// non-finite/negative [targetCalories].
  static MacroGrams gramsFromPercentages({
    required double targetCalories,
    double proteinPercent = defaultProteinPercent,
    double carbPercent = defaultCarbPercent,
    double fatPercent = defaultFatPercent,
  }) {
    if (!targetCalories.isFinite || targetCalories < 0) {
      throw ArgumentError.value(
        targetCalories,
        'targetCalories',
        'Target calories must be finite and non-negative',
      );
    }
    if (!proteinPercent.isFinite ||
        !carbPercent.isFinite ||
        !fatPercent.isFinite) {
      throw ArgumentError('Macro percentages must be finite numbers');
    }
    if (proteinPercent < 0 || carbPercent < 0 || fatPercent < 0) {
      throw ArgumentError('Macro percentages cannot be negative');
    }

    final normalized = normalizeMacros(
      proteinPercent: proteinPercent,
      carbPercent: carbPercent,
      fatPercent: fatPercent,
    );

    return MacroGrams(
      protein:
          normalized.proteinPercent /
          fullPercent *
          targetCalories /
          kcalPerGramProtein,
      carb:
          normalized.carbPercent /
          fullPercent *
          targetCalories /
          kcalPerGramCarb,
      fat:
          normalized.fatPercent / fullPercent * targetCalories / kcalPerGramFat,
    );
  }

  static double _roundToTenth(double value) =>
      (value * decimalScale).round() / decimalScale;
}
