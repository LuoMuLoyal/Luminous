import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/core/composition/composition.dart';
import 'package:luminous/features/cycle/presentation/components/catalog.dart';
import 'package:luminous/features/habit/presentation/components/catalog.dart';
import 'package:luminous/features/health_data/presentation/components/catalog.dart';
import 'package:luminous/features/health_data/presentation/widgets/activity/sleep_summary_section.dart';
import 'package:luminous/features/health_data/presentation/widgets/calendar/record_heatmap.dart';
import 'package:luminous/features/health_data/presentation/widgets/vitals/weight_trend_section.dart';
import 'package:luminous/features/labs/presentation/components/catalog.dart';
import 'package:luminous/features/meds/presentation/components/catalog.dart';
import 'package:luminous/features/plan/presentation/components/catalog.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/components/catalog.dart';
import 'package:luminous/features/record/presentation/providers/dashboard.dart';
import 'package:luminous/features/record/presentation/providers/imported/data.dart';
import 'package:luminous/features/workout/presentation/components/catalog.dart';
import 'package:luminous/features/workout/presentation/widgets/body_map_section.dart';
import 'package:luminous/features/workout/presentation/widgets/exercise_library.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/semantic.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

class _FixedRecordDate extends SelectedRecordDateNotifier {
  _FixedRecordDate(this.date);

  final DateTime date;

  @override
  DateTime build() => date;
}

DailyRecordItem _importedRecord({
  required String id,
  required DailyRecordKind kind,
  required String occurredAt,
  String? occurredTime,
  String? value,
  String? unit,
  String? source,
  Map<String, dynamic>? payload,
}) => DailyRecordItem(
  id: id,
  kind: kind,
  occurredAt: occurredAt,
  occurredTime: occurredTime,
  value: value,
  unit: unit,
  source: source,
  payload: payload,
  createdAt: '2026-06-18T07:40:00+08:00',
  updatedAt: '2026-06-18T07:40:00+08:00',
);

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

  testWidgets('WeightTrendSection plots weigh-ins from the recent week', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final records = [
      _importedRecord(
        id: 'w1',
        kind: DailyRecordKind.vital,
        occurredAt: '2026-06-11',
        occurredTime: '07:30',
        value: '70.5',
        unit: 'kg',
        payload: const {'vitalType': 'weight'},
      ),
      _importedRecord(
        id: 'w2',
        kind: DailyRecordKind.vital,
        occurredAt: '2026-06-18',
        occurredTime: '07:30',
        value: '69.8',
        unit: 'kg',
        payload: const {'vitalType': 'weight'},
      ),
      // Non-weight vitals are ignored, never plotted as weight.
      _importedRecord(
        id: 'bp',
        kind: DailyRecordKind.vital,
        occurredAt: '2026-06-18',
        occurredTime: '08:00',
        value: '118',
        unit: 'mmHg',
        payload: const {'vitalType': 'bloodPressure'},
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importedRecentRecordsProvider.overrideWith((ref) async => records),
          selectedRecordDateProvider.overrideWith(
            () => _FixedRecordDate(DateTime(2026, 6, 18)),
          ),
        ],
        child: const TestForuiApp(
          home: Scaffold(
            body: SingleChildScrollView(child: WeightTrendSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('weight-trend-card')), findsOneWidget);
    expect(find.text(l10n.recordWeightTrendLosing('0.7 kg')), findsOneWidget);
  });

  testWidgets('SleepSummarySection renders last night and week average', (
    tester,
  ) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));
    final records = [
      _importedRecord(
        id: 's0',
        kind: DailyRecordKind.sleep,
        occurredAt: '2026-06-18',
        occurredTime: '06:30',
        source: 'health_platform',
        payload: const {
          'startedAt': '2026-06-17T23:00:00',
          'endedAt': '2026-06-18T06:30:00',
        },
      ),
      _importedRecord(
        id: 's1',
        kind: DailyRecordKind.sleep,
        occurredAt: '2026-06-17',
        occurredTime: '06:00',
        payload: const {
          'startedAt': '2026-06-16T23:30:00',
          'endedAt': '2026-06-17T06:00:00',
        },
      ),
      // Records without a usable window are skipped, never synthesized.
      _importedRecord(
        id: 's2',
        kind: DailyRecordKind.sleep,
        occurredAt: '2026-06-16',
        payload: const {'durationMinutes': 420},
      ),
      // Daytime naps are not part of the night average.
      _importedRecord(
        id: 'nap',
        kind: DailyRecordKind.sleep,
        occurredAt: '2026-06-18',
        occurredTime: '14:00',
        payload: const {
          'sleepType': 'nap',
          'startedAt': '2026-06-18T13:00:00',
          'endedAt': '2026-06-18T14:00:00',
        },
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importedRecentRecordsProvider.overrideWith((ref) async => records),
          selectedRecordDateProvider.overrideWith(
            () => _FixedRecordDate(DateTime(2026, 6, 18)),
          ),
        ],
        child: const TestForuiApp(
          home: Scaffold(
            body: SingleChildScrollView(child: SleepSummarySection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sleep-summary-card')), findsOneWidget);
    expect(
      find.textContaining(l10n.recordSleepSummaryLastNightLabel),
      findsOneWidget,
    );
    expect(
      find.textContaining(l10n.recordSleepSummaryDurationHoursMinutes(7, 30)),
      findsOneWidget,
    );
    expect(find.text(l10n.recordSleepSummaryAutoBadge), findsOneWidget);
    expect(
      find.textContaining(
        l10n.recordSleepSummaryWeekAverage(
          l10n.recordSleepSummaryDurationHours(7),
        ),
      ),
      findsOneWidget,
    );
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
      recordWeightTrendId,
      recordSleepSummaryId,
      recordHabitProgressRingId,
    ];
    const mealKitIds = [
      recordMealNutritionId,
      recordMealMacroId,
      recordNutrientTargetId,
      recordMealPlanSummaryId,
    ];
    const workoutKitIds = [
      recordBodyMapId,
      recordExerciseLibraryId,
      recordTrailPreviewId,
    ];
    const labsKitIds = [
      recordLabTrendId,
      recordLabResultRowsId,
      recordLabDocumentRowId,
      recordLabTimelineId,
      recordLabBiomarkerId,
      recordLabComparisonId,
      recordLabVitalTrendId,
    ];
    const medsKitIds = [
      recordBlisterStripId,
      recordTaperTimelineId,
      recordDoseHistoryCalendarId,
    ];
    const cycleKitIds = [
      recordCycleCalendarId,
      recordCycleSymptomChipsId,
      recordCycleFlowPickerId,
    ];
    final allPluginIds = [
      ...healthKitIds,
      ...mealKitIds,
      ...workoutKitIds,
      ...labsKitIds,
      ...medsKitIds,
      ...cycleKitIds,
    ];

    final allEnabled = ComponentRegistry();
    registerRecordComponents(allEnabled);
    registerHabitComponents(allEnabled);
    registerHealthDataComponents(allEnabled);
    registerLabsComponents(allEnabled);
    registerCycleComponents(allEnabled);
    registerPlanComponents(allEnabled);
    registerMedsComponents(allEnabled);
    registerWorkoutComponents(allEnabled);
    for (final id in allPluginIds) {
      expect(allEnabled.contains(id), isTrue, reason: '${id.value} 应默认注册');
    }

    final allDisabled = ComponentRegistry();
    registerRecordComponents(allDisabled, registerMealKit: false);
    registerHabitComponents(allDisabled, registerHealthKit: false);
    registerHealthDataComponents(allDisabled, registerHealthKit: false);
    registerLabsComponents(allDisabled, registerLabsKit: false);
    registerCycleComponents(allDisabled, registerCycleKit: false);
    registerPlanComponents(allDisabled, registerMealKit: false);
    registerMedsComponents(allDisabled, registerMedsKit: false);
    registerWorkoutComponents(
      allDisabled,
      registerWorkoutKit: false,
      registerHealthKit: false,
    );
    for (final id in allPluginIds) {
      expect(allDisabled.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    // Each plugin gates only its own widgets; core record components stay.
    final healthOnly = ComponentRegistry();
    registerRecordComponents(healthOnly, registerMealKit: false);
    registerHabitComponents(healthOnly);
    registerHealthDataComponents(healthOnly);
    registerLabsComponents(healthOnly, registerLabsKit: false);
    registerCycleComponents(healthOnly, registerCycleKit: false);
    registerPlanComponents(healthOnly, registerMealKit: false);
    registerMedsComponents(healthOnly, registerMedsKit: false);
    registerWorkoutComponents(healthOnly, registerWorkoutKit: false);
    expect(healthOnly.contains(recordTimelineId), isTrue);
    for (final id in healthKitIds) {
      expect(healthOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...mealKitIds,
      ...workoutKitIds,
      ...labsKitIds,
      ...medsKitIds,
      ...cycleKitIds,
    ]) {
      expect(healthOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final mealOnly = ComponentRegistry();
    registerRecordComponents(mealOnly);
    registerHabitComponents(mealOnly, registerHealthKit: false);
    registerHealthDataComponents(mealOnly, registerHealthKit: false);
    registerLabsComponents(mealOnly, registerLabsKit: false);
    registerCycleComponents(mealOnly, registerCycleKit: false);
    registerPlanComponents(mealOnly);
    registerMedsComponents(mealOnly, registerMedsKit: false);
    registerWorkoutComponents(
      mealOnly,
      registerWorkoutKit: false,
      registerHealthKit: false,
    );
    for (final id in mealKitIds) {
      expect(mealOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...healthKitIds,
      ...workoutKitIds,
      ...labsKitIds,
      ...medsKitIds,
      ...cycleKitIds,
    ]) {
      expect(mealOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final workoutOnly = ComponentRegistry();
    registerRecordComponents(workoutOnly, registerMealKit: false);
    registerHabitComponents(workoutOnly, registerHealthKit: false);
    registerHealthDataComponents(workoutOnly, registerHealthKit: false);
    registerLabsComponents(workoutOnly, registerLabsKit: false);
    registerCycleComponents(workoutOnly, registerCycleKit: false);
    registerPlanComponents(workoutOnly, registerMealKit: false);
    registerMedsComponents(workoutOnly, registerMedsKit: false);
    registerWorkoutComponents(workoutOnly, registerHealthKit: false);
    for (final id in workoutKitIds) {
      expect(workoutOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...healthKitIds,
      ...mealKitIds,
      ...labsKitIds,
      ...medsKitIds,
      ...cycleKitIds,
    ]) {
      expect(workoutOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final labsOnly = ComponentRegistry();
    registerRecordComponents(labsOnly, registerMealKit: false);
    registerHabitComponents(labsOnly, registerHealthKit: false);
    registerHealthDataComponents(labsOnly, registerHealthKit: false);
    registerLabsComponents(labsOnly);
    registerCycleComponents(labsOnly, registerCycleKit: false);
    registerPlanComponents(labsOnly, registerMealKit: false);
    registerMedsComponents(labsOnly, registerMedsKit: false);
    registerWorkoutComponents(
      labsOnly,
      registerWorkoutKit: false,
      registerHealthKit: false,
    );
    for (final id in labsKitIds) {
      expect(labsOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...healthKitIds,
      ...mealKitIds,
      ...workoutKitIds,
      ...medsKitIds,
      ...cycleKitIds,
    ]) {
      expect(labsOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final medsOnly = ComponentRegistry();
    registerRecordComponents(medsOnly, registerMealKit: false);
    registerHabitComponents(medsOnly, registerHealthKit: false);
    registerHealthDataComponents(medsOnly, registerHealthKit: false);
    registerLabsComponents(medsOnly, registerLabsKit: false);
    registerCycleComponents(medsOnly, registerCycleKit: false);
    registerPlanComponents(medsOnly, registerMealKit: false);
    registerMedsComponents(medsOnly);
    registerWorkoutComponents(
      medsOnly,
      registerWorkoutKit: false,
      registerHealthKit: false,
    );
    for (final id in medsKitIds) {
      expect(medsOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...healthKitIds,
      ...mealKitIds,
      ...workoutKitIds,
      ...labsKitIds,
      ...cycleKitIds,
    ]) {
      expect(medsOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }

    final cycleOnly = ComponentRegistry();
    registerRecordComponents(cycleOnly, registerMealKit: false);
    registerHabitComponents(cycleOnly, registerHealthKit: false);
    registerHealthDataComponents(cycleOnly, registerHealthKit: false);
    registerLabsComponents(cycleOnly, registerLabsKit: false);
    registerCycleComponents(cycleOnly);
    registerPlanComponents(cycleOnly, registerMealKit: false);
    registerMedsComponents(cycleOnly, registerMedsKit: false);
    registerWorkoutComponents(
      cycleOnly,
      registerWorkoutKit: false,
      registerHealthKit: false,
    );
    for (final id in cycleKitIds) {
      expect(cycleOnly.contains(id), isTrue, reason: '${id.value} 应注册');
    }
    for (final id in [
      ...healthKitIds,
      ...mealKitIds,
      ...workoutKitIds,
      ...labsKitIds,
      ...medsKitIds,
    ]) {
      expect(cycleOnly.contains(id), isFalse, reason: '${id.value} 不应注册');
    }
  });
}
