import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/presentation/components/catalog.dart';
import 'package:luminous/features/record/presentation/widgets/imported/calendar/record_heatmap.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/body_map_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/workout/exercise_library.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/semantic.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

void main() {
  setUp(KvTestStore.install);

  testWidgets('RecordHeatmap renders month cells and taps select a date', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    DateTime? tapped;
    await tester.pumpWidget(
      TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: RecordHeatmap(
              month: DateTime(2026, 6),
              l10n: l10n,
              onDayTap: (date) => tapped = date,
              days: const [
                RecordCalendarDay(
                  day: 1,
                  inMonth: true,
                  selected: false,
                  markers: [SemanticColor.primary],
                ),
                RecordCalendarDay(
                  day: 2,
                  inMonth: true,
                  selected: true,
                  markers: [SemanticColor.primary, SemanticColor.info],
                  hasAlert: true,
                ),
                RecordCalendarDay(
                  day: 3,
                  inMonth: true,
                  selected: false,
                  markers: [],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.recordHeatmapTitle), findsOneWidget);
    expect(find.text(l10n.recordHeatmapLess), findsOneWidget);
    expect(find.text(l10n.recordHeatmapMore), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(tapped, DateTime(2026, 6, 2));
  });

  testWidgets('BodyMapSection renders vendored muscle map', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(body: SingleChildScrollView(child: BodyMapSection())),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('body-map-card')), findsOneWidget);
    expect(find.text(l10n.recordBodyMapTitle), findsOneWidget);
    expect(find.text(l10n.recordBodyMapFront), findsOneWidget);
    expect(find.text(l10n.recordBodyMapBack), findsOneWidget);
  });

  testWidgets('ExerciseLibrarySection filters vendored exercise database', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    await tester.pumpWidget(
      const TestForuiApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ExerciseLibrarySection()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('exercise-library-card')), findsOneWidget);
    expect(find.text(l10n.recordExerciseLibraryTitle), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('exercise-library-search')),
      'zzzz-no-such-exercise',
    );
    await tester.pump();
    expect(find.text(l10n.recordExerciseLibraryEmpty), findsOneWidget);
  });

  test('imported widgets are gated by their official builtin plugin', () {
    const healthKitIds = [
      recordHeatmapId,
      recordMeasurementProgressId,
      recordHydrationId,
      recordGoalRingId,
      recordHealthTrendId,
      recordWeekBarsId,
      recordTrendBarId,
      recordSleepChartId,
    ];
    const mealKitIds = [
      recordMealNutritionId,
      recordMealMacroId,
      recordNutrientTargetId,
    ];
    const workoutKitIds = [
      recordBodyMapId,
      recordExerciseLibraryId,
      recordTrailPreviewId,
    ];

    final allEnabled = ComponentRegistry();
    registerRecordComponents(allEnabled);
    for (final id in [...healthKitIds, ...mealKitIds, ...workoutKitIds]) {
      expect(allEnabled.contains(id), isTrue, reason: '${id.value} 应默认注册');
    }

    final allDisabled = ComponentRegistry();
    registerRecordComponents(
      allDisabled,
      registerHealthKit: false,
      registerMealKit: false,
      registerWorkoutKit: false,
    );
    for (final id in [...healthKitIds, ...mealKitIds, ...workoutKitIds]) {
      expect(allDisabled.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    // Each plugin gates only its own widgets; core record components stay.
    final healthOnly = ComponentRegistry();
    registerRecordComponents(
      healthOnly,
      registerMealKit: false,
      registerWorkoutKit: false,
    );
    expect(healthOnly.contains(recordTimelineId), isTrue);
    for (final id in healthKitIds) {
      expect(healthOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [...mealKitIds, ...workoutKitIds]) {
      expect(healthOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final mealOnly = ComponentRegistry();
    registerRecordComponents(
      mealOnly,
      registerHealthKit: false,
      registerWorkoutKit: false,
    );
    for (final id in mealKitIds) {
      expect(mealOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [...healthKitIds, ...workoutKitIds]) {
      expect(mealOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final workoutOnly = ComponentRegistry();
    registerRecordComponents(
      workoutOnly,
      registerHealthKit: false,
      registerMealKit: false,
    );
    for (final id in workoutKitIds) {
      expect(workoutOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [...healthKitIds, ...mealKitIds]) {
      expect(workoutOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }
  });
}
