import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/domain/repositories/cycle.dart';
import 'package:luminous/features/record/domain/repositories/labs.dart';
import 'package:luminous/features/record/domain/repositories/meds.dart';
import 'package:luminous/features/record/domain/repositories/plan.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/calendar_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/flow_picker_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/cycle/sections/symptom_chips_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/biomarker_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/comparison_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/result_rows_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/lab/sections/trend_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/meal/plan_summary_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/blister_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/history_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/taper_section.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

class _FakePlanRepository implements PlanRepository {
  _FakePlanRepository(this.plans);

  final List<MealPlan> plans;

  @override
  TaskEither<LucentFailure, MealPlanListData> listPlans({
    bool? active,
    int? limit,
  }) => TaskEither.right(MealPlanListData(items: plans, total: plans.length));

  @override
  TaskEither<LucentFailure, MealPlan> createPlan(CreateMealPlanInput input) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, MealPlan> getPlan(String id) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, MealPlan> updatePlan(
    String id,
    UpdateMealPlanInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deletePlan(String id) =>
      throw UnimplementedError();
}

class _FakeLabsRepository implements LabsRepository {
  _FakeLabsRepository({
    required this.summaries,
    required this.report,
    required this.trends,
  });

  final List<LabReportSummary> summaries;
  final LabReport report;
  final LabTrendData trends;

  @override
  TaskEither<LucentFailure, LabReportListData> listLabs({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) => TaskEither.right(
    LabReportListData(items: summaries, total: summaries.length),
  );

  @override
  TaskEither<LucentFailure, LabReport> getLab(String id) =>
      TaskEither.right(report);

  @override
  TaskEither<LucentFailure, LabTrendData> listLabTrends({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  }) => TaskEither.right(trends);

  @override
  TaskEither<LucentFailure, LabReport> createLab(CreateLabInput input) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, LabReport> updateLab(
    String id,
    UpdateLabInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deleteLab(String id) =>
      throw UnimplementedError();
}

class _FakeMedsRepository implements MedsRepository {
  _FakeMedsRepository({
    required this.stock,
    required this.taper,
    required this.history,
  });

  final List<MedStockItem> stock;
  final TaperData taper;
  final DoseHistoryData history;

  @override
  TaskEither<LucentFailure, MedStockListData> listStock() =>
      TaskEither.right(MedStockListData(items: stock));

  @override
  TaskEither<LucentFailure, TaperData> getTaper(String medId) =>
      TaskEither.right(taper);

  @override
  TaskEither<LucentFailure, DoseHistoryData> getDoseHistory(DateTime month) =>
      TaskEither.right(history);

  @override
  TaskEither<LucentFailure, MedStockItem> saveStock(
    String medId,
    SaveStockInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deleteStock(String medId) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, TaperData> saveTaper(
    String medId,
    SaveTaperInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deleteTaper(String medId) =>
      throw UnimplementedError();
}

class _FakeCycleRepository implements CycleRepository {
  _FakeCycleRepository(List<CycleEntry> initialEntries)
    : entries = [...initialEntries];

  final List<CycleEntry> entries;
  String? updatedId;
  UpdateCycleInput? updatedInput;
  CreateCycleInput? createdInput;

  @override
  TaskEither<LucentFailure, CycleListData> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) => TaskEither.right(
    CycleListData(items: List<CycleEntry>.unmodifiable(entries), total: entries.length),
  );

  @override
  TaskEither<LucentFailure, CycleEntry> createCycle(CreateCycleInput input) {
    createdInput = input;
    final created = CycleEntry(
      id: 'cycle-created',
      date: input.date,
      type: input.type,
      flow: input.flow,
      symptoms: input.symptoms ?? const [],
      predicted: input.predicted ?? false,
      uncertain: input.uncertain ?? false,
      createdAt: DateTime(2026, 6, 1),
      updatedAt: DateTime(2026, 6, 1),
    );
    entries.add(created);
    return TaskEither.right(created);
  }

  @override
  TaskEither<LucentFailure, CycleEntry> getCycle(String id) =>
      TaskEither.right(entries.firstWhere((e) => e.id == id));

  @override
  TaskEither<LucentFailure, CycleEntry> updateCycle(
    String id,
    UpdateCycleInput input,
  ) {
    updatedId = id;
    updatedInput = input;
    final index = entries.indexWhere((e) => e.id == id);
    final current = entries[index];
    final next = CycleEntry(
      id: current.id,
      date: input.date ?? current.date,
      type: input.type ?? current.type,
      flow: input.flow ?? current.flow,
      symptoms: input.symptoms ?? current.symptoms,
      predicted: input.predicted ?? current.predicted,
      uncertain: input.uncertain ?? current.uncertain,
      createdAt: current.createdAt,
      updatedAt: DateTime(2026, 6, 2),
    );
    entries[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, void> deleteCycle(String id) =>
      throw UnimplementedError();
}

Widget _host(Widget child, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: TestForuiApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  setUp(KvTestStore.install);

  final createdAt = DateTime(2026, 6, 1);

  group('meal plan summary', () {
    testWidgets('renders active plan from repository', (tester) async {
      final plan = MealPlan(
        id: 'p1',
        title: '高蛋白餐单',
        goal: '减脂',
        calories: 1800,
        days: 14,
        mealsPerDay: 4,
        active: true,
        day: 3,
        tags: const ['高蛋白'],
        proteinG: 120,
        createdAt: createdAt,
        updatedAt: createdAt,
      );
      await tester.pumpWidget(
        _host(
          const MealPlanSummarySection(),
          [planRepositoryProvider.overrideWithValue(_FakePlanRepository([plan]))],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meal-plan-summary-card')), findsOneWidget);
      expect(find.text('高蛋白餐单'), findsOneWidget);
    });

    testWidgets('hides when no active plan', (tester) async {
      await tester.pumpWidget(
        _host(
          const MealPlanSummarySection(),
          [planRepositoryProvider.overrideWithValue(_FakePlanRepository([]))],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meal-plan-summary-card')), findsNothing);
    });
  });

  group('labs sections', () {
    final point1 = LabTrendPoint(
      reportId: 'r1',
      occurredAt: DateTime(2026, 5, 1),
      value: 5.2,
      flag: LabResultFlag.normal,
      low: 4,
      high: 6,
    );
    final point2 = LabTrendPoint(
      reportId: 'r2',
      occurredAt: DateTime(2026, 6, 1),
      value: 6.4,
      flag: LabResultFlag.high,
      low: 4,
      high: 6,
      delta: 1.2,
      deltaPct: 23.1,
    );
    final series = LabTrendSeries(
      name: 'HbA1c',
      unit: '%',
      points: [point1, point2],
    );
    final summary = LabReportSummary(
      id: 'r2',
      title: '6月复查',
      occurredAt: DateTime(2026, 6, 1),
      resultCount: 1,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final report = LabReport(
      id: 'r2',
      title: '6月复查',
      occurredAt: DateTime(2026, 6, 1),
      results: [
        const LabResult(
          id: 'res1',
          name: 'HbA1c',
          value: 6.4,
          unit: '%',
          low: 4,
          high: 6,
          flag: LabResultFlag.high,
          position: 0,
        ),
      ],
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    final repo = _FakeLabsRepository(
      summaries: [summary],
      report: report,
      trends: LabTrendData(series: [series], total: 1),
    );

    testWidgets('trend section renders readable series', (tester) async {
      await tester.pumpWidget(
        _host(
          const LabTrendSection(),
          [labsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lab-trend-card')), findsOneWidget);
      expect(find.text('HbA1c'), findsOneWidget);
    });

    testWidgets('result rows render latest report', (tester) async {
      await tester.pumpWidget(
        _host(
          const LabResultRowsSection(),
          [labsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lab-result-rows')), findsOneWidget);
      expect(find.text('6月复查'), findsOneWidget);
    });

    testWidgets('biomarker and comparison read range-bearing trends', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: [LabBiomarkerSection(), LabComparisonSection()],
          ),
          [labsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lab-biomarker-card')), findsOneWidget);
      expect(find.byKey(const Key('lab-comparison-table')), findsOneWidget);
    });
  });

  group('medicine sections', () {
    const stockItem = MedStockItem(
      medId: 'm1',
      name: '二甲双胍',
      stock: 12,
      total: 30,
    );
    final taper = TaperData(
      medId: 'm1',
      startDate: DateTime(2026, 6, 1),
      phases: [
        TaperPhase(
          dose: 2,
          unit: '片',
          days: 7,
          startDate: DateTime(2026, 6, 1),
          endDate: DateTime(2026, 6, 7),
        ),
        TaperPhase(dose: 1, unit: '片', startDate: DateTime(2026, 6, 8)),
      ],
    );
    final history = DoseHistoryData(
      month: DateTime(2026, 6),
      days: [
        DoseHistoryDay(
          date: DateTime(2026, 6, 18),
          taken: 2,
          skipped: 0,
          missed: 0,
          planned: 2,
        ),
      ],
      totals: const DoseHistoryTotals(
        taken: 2,
        skipped: 0,
        missed: 0,
        planned: 2,
      ),
      adherence: 1,
    );
    final repo = _FakeMedsRepository(
      stock: [stockItem],
      taper: taper,
      history: history,
    );

    testWidgets('blister strip renders stock medicines', (tester) async {
      await tester.pumpWidget(
        _host(
          const BlisterStripSection(),
          [medsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('medicine-blister-strip')), findsOneWidget);
    });

    testWidgets('taper timeline renders configured phases', (tester) async {
      await tester.pumpWidget(
        _host(
          const TaperTimelineSection(),
          [medsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('medicine-taper-timeline')), findsOneWidget);
      expect(find.textContaining('二甲双胍'), findsOneWidget);
    });

    testWidgets('dose history calendar renders monthly aggregation', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const DoseHistoryCalendarSection(),
          [medsRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dose-history-calendar')), findsOneWidget);
      expect(find.text('服药历史'), findsOneWidget);
    });
  });

  group('cycle sections', () {
    final entries = [
      CycleEntry(
        id: 'c1',
        date: DateTime(2026, 6, 18),
        type: CycleEntryType.period,
        flow: CycleFlow.heavy,
        symptoms: const [],
        predicted: false,
        uncertain: false,
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
      CycleEntry(
        id: 'c2',
        date: DateTime(2026, 6, 18),
        type: CycleEntryType.symptoms,
        symptoms: const ['cramps', 'headache'],
        predicted: false,
        uncertain: false,
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
    ];
    final repo = _FakeCycleRepository(entries);

    testWidgets('symptom chips show logged symptoms', (tester) async {
      await tester.pumpWidget(
        _host(
          const CycleSymptomChipsSection(),
          [cycleRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cycle-symptom-chips')), findsOneWidget);
      expect(find.text('Cramps'), findsOneWidget);
    });

    testWidgets('symptom chip toggles update the latest symptom event', (
      tester,
    ) async {
      final editable = _FakeCycleRepository(entries);
      await tester.pumpWidget(
        _host(
          const CycleSymptomChipsSection(),
          [cycleRepositoryProvider.overrideWithValue(editable)],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cramps'));
      await tester.pumpAndSettle();
      expect(editable.updatedId, 'c2');
      expect(editable.updatedInput?.symptoms, ['headache']);
    });

    testWidgets('flow picker reflects latest period flow', (tester) async {
      await tester.pumpWidget(
        _host(
          const CycleFlowPickerSection(),
          [cycleRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cycle-flow-picker')), findsOneWidget);
      expect(find.text('经期流量'), findsOneWidget);
    });

    testWidgets('flow selection updates the latest period event', (
      tester,
    ) async {
      final editable = _FakeCycleRepository(entries);
      await tester.pumpWidget(
        _host(
          const CycleFlowPickerSection(),
          [cycleRepositoryProvider.overrideWithValue(editable)],
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(editable.updatedId, 'c1');
      expect(editable.updatedInput?.flow, CycleFlow.light);
    });

    testWidgets('calendar mounts with cycle event data', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [cycleRepositoryProvider.overrideWithValue(repo)],
          child: const TestForuiApp(
            home: Scaffold(
              body: SizedBox(
                height: 600,
                child: SingleChildScrollView(child: CycleCalendarSection()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cycle-calendar')), findsOneWidget);
    });
  });
}
