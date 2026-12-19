import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/nutrition/macro_utils.dart';

void main() {
  group('normalizeMacros', () {
    test('keeps a clean split unchanged', () {
      final result = MacroUtils.normalizeMacros(
        proteinPercent: 20,
        carbPercent: 50,
        fatPercent: 30,
      );
      expect(result.proteinPercent, 20);
      expect(result.carbPercent, 50);
      expect(result.fatPercent, 30);
    });

    test('rounds to one decimal and lets fat absorb rounding error', () {
      final result = MacroUtils.normalizeMacros(
        proteinPercent: 33.333,
        carbPercent: 33.333,
        fatPercent: 33.334,
      );
      expect(result.proteinPercent, 33.3);
      expect(result.carbPercent, 33.3);
      expect(result.fatPercent, 33.4);
      expect(
        result.proteinPercent + result.carbPercent + result.fatPercent,
        closeTo(100, 1e-9),
      );
    });

    test('clamps negative and over-100 values', () {
      final result = MacroUtils.normalizeMacros(
        proteinPercent: -10,
        carbPercent: 120,
        fatPercent: 30,
      );
      expect(result.proteinPercent, 0);
      expect(result.carbPercent, 100);
      expect(result.fatPercent, 0);
    });

    test(
      'scales protein and carb proportionally when their sum exceeds 100',
      () {
        final a = MacroUtils.normalizeMacros(
          proteinPercent: 80,
          carbPercent: 80,
          fatPercent: 20,
        );
        expect(a.proteinPercent, 50);
        expect(a.carbPercent, 50);
        expect(a.fatPercent, 0);

        final b = MacroUtils.normalizeMacros(
          proteinPercent: 70,
          carbPercent: 40,
          fatPercent: 10,
        );
        expect(b.proteinPercent, 63.6);
        expect(b.carbPercent, 36.4);
        expect(b.fatPercent, 0);
        expect(
          b.proteinPercent + b.carbPercent + b.fatPercent,
          closeTo(100, 1e-9),
        );
      },
    );

    test('all-zero input assigns 100% to fat (upstream remainder rule)', () {
      final result = MacroUtils.normalizeMacros(
        proteinPercent: 0,
        carbPercent: 0,
        fatPercent: 0,
      );
      expect(result.proteinPercent, 0);
      expect(result.carbPercent, 0);
      expect(result.fatPercent, 100);
    });

    test('rejects non-finite inputs', () {
      expect(
        () => MacroUtils.normalizeMacros(
          proteinPercent: double.nan,
          carbPercent: 50,
          fatPercent: 50,
        ),
        throwsArgumentError,
      );
      expect(
        () => MacroUtils.normalizeMacros(
          proteinPercent: 20,
          carbPercent: double.infinity,
          fatPercent: 30,
        ),
        throwsArgumentError,
      );
    });
  });

  group('isValidMacros and getMacroTotal', () {
    test('accepts totals within ±1% tolerance', () {
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: 20,
          carbPercent: 50,
          fatPercent: 30,
        ),
        isTrue,
      );
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: 20,
          carbPercent: 50,
          fatPercent: 29,
        ),
        isTrue,
      );
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: 20,
          carbPercent: 50,
          fatPercent: 28,
        ),
        isFalse,
      );
    });

    test('rejects negatives and non-finite values', () {
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: -1,
          carbPercent: 51,
          fatPercent: 50,
        ),
        isFalse,
      );
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: double.nan,
          carbPercent: 50,
          fatPercent: 50,
        ),
        isFalse,
      );
      expect(
        MacroUtils.isValidMacros(
          proteinPercent: double.infinity,
          carbPercent: 0,
          fatPercent: 0,
        ),
        isFalse,
      );
    });

    test('getMacroTotal sums the three percentages', () {
      expect(
        MacroUtils.getMacroTotal(
          proteinPercent: 20,
          carbPercent: 50,
          fatPercent: 30,
        ),
        100,
      );
    });
  });

  group('gramsFromPercentages', () {
    test('matches upstream default 20/50/30 test vector at 2000 kcal', () {
      final macros = MacroUtils.gramsFromPercentages(targetCalories: 2000);
      expect(macros.protein, closeTo(100, 0.01));
      expect(macros.carb, closeTo(250, 0.01));
      expect(macros.fat, closeTo(66.67, 0.01));
    });

    test('matches upstream custom 30/40/30 test vector at 2000 kcal', () {
      final macros = MacroUtils.gramsFromPercentages(
        targetCalories: 2000,
        proteinPercent: 30,
        carbPercent: 40,
        fatPercent: 30,
      );
      expect(macros.protein, closeTo(150, 0.01));
      expect(macros.carb, closeTo(200, 0.01));
      expect(macros.fat, closeTo(66.67, 0.01));
    });

    test('normalizes percentages before computing grams', () {
      final macros = MacroUtils.gramsFromPercentages(
        targetCalories: 2000,
        proteinPercent: 33.33,
        carbPercent: 33.33,
        fatPercent: 33.33,
      );
      // Normalized to 33.3 / 33.3 / 33.4.
      expect(macros.protein, closeTo(166.5, 0.01));
      expect(macros.carb, closeTo(166.5, 0.01));
      expect(macros.fat, closeTo(2000 * 0.334 / 9, 0.01));
    });

    test('zero calories yields zero grams', () {
      final macros = MacroUtils.gramsFromPercentages(targetCalories: 0);
      expect(macros.protein, 0);
      expect(macros.carb, 0);
      expect(macros.fat, 0);
    });

    test('rejects invalid inputs', () {
      expect(
        () => MacroUtils.gramsFromPercentages(targetCalories: -1),
        throwsArgumentError,
      );
      expect(
        () => MacroUtils.gramsFromPercentages(targetCalories: double.nan),
        throwsArgumentError,
      );
      expect(
        () => MacroUtils.gramsFromPercentages(
          targetCalories: 2000,
          proteinPercent: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => MacroUtils.gramsFromPercentages(
          targetCalories: 2000,
          fatPercent: double.infinity,
        ),
        throwsArgumentError,
      );
    });
  });
}
