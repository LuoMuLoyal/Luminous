import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/domain/nutrition/bmi_calculator.dart';

void main() {
  group('BmiCalculator.calculate', () {
    test('matches upstream normal-weight vector', () {
      expect(
        BmiCalculator.calculate(weightKg: 70, heightCm: 175),
        closeTo(22.86, 0.01),
      );
    });

    test('matches upstream low and high weight edge vectors', () {
      expect(
        BmiCalculator.calculate(weightKg: 40, heightCm: 160),
        closeTo(15.625, 0.01),
      );
      expect(
        BmiCalculator.calculate(weightKg: 120, heightCm: 180),
        closeTo(37.04, 0.01),
      );
    });

    test('calculateFromMeters agrees with centimeter form', () {
      expect(
        BmiCalculator.calculateFromMeters(weightKg: 70, heightM: 1.75),
        closeTo(BmiCalculator.calculate(weightKg: 70, heightCm: 175), 1e-9),
      );
    });

    test('rejects invalid height and weight', () {
      expect(
        () => BmiCalculator.calculate(weightKg: 70, heightCm: 0),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculate(weightKg: 70, heightCm: -10),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculate(weightKg: 0, heightCm: 175),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculate(weightKg: -5, heightCm: 175),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculate(weightKg: double.nan, heightCm: 175),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculateFromMeters(weightKg: 70, heightM: 0),
        throwsArgumentError,
      );
      expect(
        () => BmiCalculator.calculateFromMeters(
          weightKg: 70,
          heightM: double.infinity,
        ),
        throwsArgumentError,
      );
    });
  });

  group('BmiCalculator.category', () {
    test('uses WHO thresholds at exact boundaries', () {
      expect(BmiCalculator.category(18.49), BmiCategory.underweight);
      expect(BmiCalculator.category(18.5), BmiCategory.normal);
      expect(BmiCalculator.category(24.99), BmiCategory.normal);
      expect(BmiCalculator.category(25), BmiCategory.overweight);
      expect(BmiCalculator.category(29.99), BmiCategory.overweight);
      expect(BmiCalculator.category(30), BmiCategory.obese);
    });

    test('rejects non-positive or non-finite BMI', () {
      expect(() => BmiCalculator.category(0), throwsArgumentError);
      expect(() => BmiCalculator.category(-1), throwsArgumentError);
      expect(() => BmiCalculator.category(double.nan), throwsArgumentError);
      expect(
        () => BmiCalculator.category(double.infinity),
        throwsArgumentError,
      );
    });
  });
}
