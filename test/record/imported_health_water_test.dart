import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/widgets/common/feedback/page_state.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/surface.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/water/drop_gauge.dart';
import 'package:luminous/features/record/presentation/widgets/imported/health/water/drop_gauge_section.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_forui_app.dart';

RecordDashboard _dashboardWithWater(String value) => RecordDashboard(
  selectedDate: DateTime(2026, 6, 18),
  selectedDay: 18,
  monthDays: const [],
  quickActions: const [],
  summary: RecordDaySummary(
    items: [
      RecordSummaryItem(
        type: RecordEntryType.water,
        iconName: 'droplets',
        titleKey: RecordCopyKey.typeWater,
        value: value,
        accent: SemanticColor.primary,
        softColor: SemanticColor.neutral,
      ),
    ],
  ),
  filters: const [],
  timeline: const [],
  trends: const [],
);

void main() {
  testWidgets('water drop gauge section shows today amount over target', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordSurfaceStateProvider.overrideWithValue(
            PageViewStateReady(_dashboardWithWater('1000')),
          ),
        ],
        child: const TestForuiApp(
          home: Scaffold(
            body: SingleChildScrollView(child: WaterDropGaugeSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('water-drop-gauge-card')), findsOneWidget);
    expect(find.byKey(const Key('water-drop-gauge')), findsOneWidget);
    expect(find.text('1000 / 2000 ml'), findsOneWidget);
  });

  testWidgets('water drop gauge does not render before dashboard is ready', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recordSurfaceStateProvider.overrideWithValue(
            const PageViewStateLoading(),
          ),
        ],
        child: const TestForuiApp(
          home: Scaffold(
            body: SingleChildScrollView(child: WaterDropGaugeSection()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('water-drop-gauge-card')), findsNothing);
  });

  testWidgets('water drop gauge handles zero goal without dividing by zero', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(
          body: WaterDropGauge(
            currentMl: 500,
            goalMl: 0,
            color: Color(0xFF2F80ED),
            trackColor: Color(0x332F80ED),
            amountLabel: '500 / 0 ml',
            semanticsLabel: 'Hydration, 500 / 0 ml',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('500 / 0 ml'), findsOneWidget);
    expect(find.bySemanticsLabel('Hydration, 500 / 0 ml'), findsOneWidget);
  });
}
