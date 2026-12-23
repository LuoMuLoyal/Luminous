import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/reports/biomarker_models.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/reports/vital_models.dart';
import 'package:luminous/features/record/presentation/widgets/imported/vitals/trend_indicator.dart';
import 'package:luminous/features/record/presentation/widgets/imported/vitals/vital_input_field.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_forui_app.dart';

void main() {
  testWidgets('trend indicator shows sign, icon and accessible label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(
          body: Row(
            children: [
              TrendIndicator(
                direction: TrendDirection.increasing,
                percentageChange: 12.5,
              ),
              TrendIndicator(
                direction: TrendDirection.decreasing,
                percentageChange: -3,
              ),
              TrendIndicator(
                direction: TrendDirection.stable,
                percentageChange: 0,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('+12.5%'), findsOneWidget);
    expect(find.text('-3.0%'), findsOneWidget);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.bySemanticsLabel('+12.5%'), findsOneWidget);
  });

  testWidgets('vital input field parses numeric input', (tester) async {
    double? changed;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: VitalInputField(
            type: VitalType.heartRate,
            label: 'Heart rate',
            initialValue: 72,
            onValueChanged: (value) => changed = value,
          ),
        ),
      ),
    );

    expect(find.text('Heart rate (bpm)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('vital-input-primary')), '88');
    expect(changed, 88);
  });

  testWidgets('vital input field toggles adherence values', (tester) async {
    double? changed;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: VitalInputField(
            type: VitalType.medicationAdherence,
            label: 'Medication taken',
            onValueChanged: (value) => changed = value,
          ),
        ),
      ),
    );

    expect(find.text('Medication taken'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vital-input-toggle')));
    await tester.pumpAndSettle();
    expect(changed, 1);
  });
}
