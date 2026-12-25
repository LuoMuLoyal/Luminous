import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/cycle/domain/entities/entry.dart';
import 'package:luminous/features/cycle/domain/repositories/cycle.dart';
import 'package:luminous/features/cycle/presentation/providers/data_access.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/calendar_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/flow_picker_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/phase_cards_section.dart';
import 'package:luminous/features/cycle/presentation/widgets/sections/symptom_chips_section.dart';
import 'package:luminous/features/labs/domain/entities/report.dart';
import 'package:luminous/features/labs/domain/repositories/labs.dart';
import 'package:luminous/features/labs/presentation/providers/data_access.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/biomarker_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/comparison_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/document_row_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/result_rows_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/timeline_section.dart';
import 'package:luminous/features/labs/presentation/widgets/sections/trend_section.dart';
import 'package:luminous/features/plan/domain/entities/plan.dart';
import 'package:luminous/features/plan/domain/repositories/plan.dart';
import 'package:luminous/features/plan/presentation/providers/data_access.dart';
import 'package:luminous/features/plan/presentation/widgets/plan_summary_section.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/domain/repositories/meds.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/blister_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/history_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/medicine_card_section.dart';
import 'package:luminous/features/record/presentation/widgets/imported/medicine/sections/taper_section.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';

DateTime get createdAt => DateTime(2026, 6, 1);

class _FakePlanRepository implements PlanRepository {
  _FakePlanRepository(List<MealPlan> initialPlans) : plans = [...initialPlans];

  final List<MealPlan> plans;
  CreateMealPlanInput? createdInput;
  String? updatedId;
  UpdateMealPlanInput? updatedInput;
  String? deletedId;

  @override
  TaskEither<LucentFailure, MealPlanListData> listPlans({
    bool? active,
    int? limit,
  }) => TaskEither.right(MealPlanListData(items: plans, total: plans.length));

  @override
  TaskEither<LucentFailure, MealPlan> createPlan(CreateMealPlanInput input) {
    createdInput = input;
    final plan = MealPlan(
      id: 'plan-created',
      title: input.title,
      goal: input.goal,
      subtitle: input.subtitle,
      calories: input.calories,
      days: input.days,
      mealsPerDay: input.mealsPerDay,
      proteinG: input.proteinG,
      carbsG: input.carbsG,
      fatG: input.fatG,
      tags: input.tags ?? const [],
      difficulty: input.difficulty,
      active: input.active ?? false,
      day: input.day ?? 1,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    plans.add(plan);
    return TaskEither.right(plan);
  }

  @override
  TaskEither<LucentFailure, MealPlan> getPlan(String id) =>
      TaskEither.right(plans.firstWhere((plan) => plan.id == id));

  @override
  TaskEither<LucentFailure, MealPlan> updatePlan(
    String id,
    UpdateMealPlanInput input,
  ) {
    updatedId = id;
    updatedInput = input;
    final index = plans.indexWhere((plan) => plan.id == id);
    final current = plans[index];
    final next = MealPlan(
      id: current.id,
      title: input.title,
      goal: input.goal,
      subtitle: input.subtitle,
      calories: input.calories,
      days: input.days,
      mealsPerDay: input.mealsPerDay,
      proteinG: input.proteinG,
      carbsG: input.carbsG,
      fatG: input.fatG,
      tags: input.tags,
      difficulty: input.difficulty,
      active: input.active,
      day: input.day,
      createdAt: current.createdAt,
      updatedAt: createdAt,
    );
    plans[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, void> deletePlan(String id) {
    deletedId = id;
    plans.removeWhere((plan) => plan.id == id);
    return TaskEither.right(null);
  }
}

class _FakeLabsRepository implements LabsRepository {
  _FakeLabsRepository({
    required List<LabReportSummary> summaries,
    required this.report,
    required this.trends,
  }) : summaries = [...summaries];

  final List<LabReportSummary> summaries;
  LabReport report;
  LabTrendData trends;
  CreateLabInput? createdInput;
  String? updatedId;
  UpdateLabInput? updatedInput;
  String? deletedId;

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
  TaskEither<LucentFailure, LabReport> createLab(CreateLabInput input) {
    createdInput = input;
    final saved = _reportFromInput(
      id: 'lab-created',
      title: input.title,
      type: input.type,
      lab: input.lab,
      occurredAt: input.occurredAt,
      note: input.note,
      source: input.source,
      results: input.results ?? const [],
    );
    report = saved;
    summaries.insert(
      0,
      LabReportSummary(
        id: saved.id,
        title: saved.title,
        type: saved.type,
        lab: saved.lab,
        occurredAt: saved.occurredAt,
        source: saved.source,
        resultCount: saved.results.length,
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
    );
    return TaskEither.right(saved);
  }

  @override
  TaskEither<LucentFailure, LabReport> updateLab(
    String id,
    UpdateLabInput input,
  ) {
    updatedId = id;
    updatedInput = input;
    final saved = _reportFromInput(
      id: id,
      title: input.title,
      type: input.type,
      lab: input.lab,
      occurredAt: input.occurredAt,
      note: input.note,
      source: input.source,
      results: input.results,
    );
    report = saved;
    final index = summaries.indexWhere((summary) => summary.id == id);
    if (index >= 0) {
      summaries[index] = LabReportSummary(
        id: id,
        title: saved.title,
        type: saved.type,
        lab: saved.lab,
        occurredAt: saved.occurredAt,
        source: saved.source,
        resultCount: saved.results.length,
        createdAt: createdAt,
        updatedAt: createdAt,
      );
    }
    return TaskEither.right(saved);
  }

  @override
  TaskEither<LucentFailure, void> deleteLab(String id) {
    deletedId = id;
    summaries.removeWhere((summary) => summary.id == id);
    return TaskEither.right(null);
  }

  LabReport _reportFromInput({
    required String id,
    required String title,
    required String? type,
    required String? lab,
    required DateTime occurredAt,
    required String? note,
    required String? source,
    required List<LabResultInput> results,
  }) {
    return LabReport(
      id: id,
      title: title,
      type: type,
      lab: lab,
      occurredAt: occurredAt,
      note: note,
      source: source,
      results: [
        for (var i = 0; i < results.length; i++)
          LabResult(
            id: 'result-$i',
            name: results[i].name,
            value: results[i].value,
            text: results[i].text,
            unit: results[i].unit,
            low: results[i].low,
            high: results[i].high,
            rangeText: results[i].rangeText,
            flag: results[i].flag ?? LabResultFlag.unknown,
            position: results[i].position ?? i,
          ),
      ],
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }
}

class _FakeMedsRepository implements MedsRepository {
  _FakeMedsRepository({
    required List<MedStockItem> stock,
    required this.taper,
    required this.history,
  }) : stock = [...stock];

  final List<MedStockItem> stock;
  TaperData taper;
  final DoseHistoryData history;
  String? savedStockId;
  SaveStockInput? savedStockInput;
  String? deletedStockId;
  String? savedTaperId;
  SaveTaperInput? savedTaperInput;
  String? deletedTaperId;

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
  ) {
    savedStockId = medId;
    savedStockInput = input;
    final index = stock.indexWhere((item) => item.medId == medId);
    final current = stock[index];
    final next = MedStockItem(
      medId: current.medId,
      name: current.name,
      strength: current.strength,
      stock: input.stock,
      total: input.total,
      refillAt: input.refillAt,
      updatedAt: createdAt,
    );
    stock[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, void> deleteStock(String medId) {
    deletedStockId = medId;
    final index = stock.indexWhere((item) => item.medId == medId);
    if (index >= 0) {
      stock[index] = MedStockItem(
        medId: stock[index].medId,
        name: stock[index].name,
        strength: stock[index].strength,
      );
    }
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, TaperData> saveTaper(
    String medId,
    SaveTaperInput input,
  ) {
    savedTaperId = medId;
    savedTaperInput = input;
    final saved = TaperData(
      medId: medId,
      startDate: input.startDate,
      phases: [
        for (final phase in input.phases)
          TaperPhase(dose: phase.dose, unit: phase.unit, days: phase.days),
      ],
    );
    taper = saved;
    return TaskEither.right(saved);
  }

  @override
  TaskEither<LucentFailure, void> deleteTaper(String medId) {
    deletedTaperId = medId;
    taper = TaperData(medId: medId, phases: const []);
    return TaskEither.right(null);
  }
}

class _FakeCycleRepository implements CycleRepository {
  _FakeCycleRepository(List<CycleEntry> initialEntries)
    : entries = [...initialEntries];

  final List<CycleEntry> entries;
  String? updatedId;
  UpdateCycleInput? updatedInput;
  CreateCycleInput? createdInput;
  String? deletedId;

  @override
  TaskEither<LucentFailure, CycleListData> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) => TaskEither.right(
    CycleListData(
      items: List<CycleEntry>.unmodifiable(entries),
      total: entries.length,
    ),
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
      date: input.date,
      type: input.type,
      flow: input.flow,
      symptoms: input.symptoms,
      predicted: input.predicted,
      uncertain: input.uncertain,
      createdAt: current.createdAt,
      updatedAt: DateTime(2026, 6, 2),
    );
    entries[index] = next;
    return TaskEither.right(next);
  }

  @override
  TaskEither<LucentFailure, void> deleteCycle(String id) {
    deletedId = id;
    entries.removeWhere((entry) => entry.id == id);
    return TaskEither.right(null);
  }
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
        _host(const MealPlanSummarySection(), [
          planRepositoryProvider.overrideWithValue(_FakePlanRepository([plan])),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meal-plan-summary-card')), findsOneWidget);
      expect(find.text('高蛋白餐单'), findsOneWidget);
    });

    testWidgets('hides when no active plan', (tester) async {
      await tester.pumpWidget(
        _host(const MealPlanSummarySection(), [
          planRepositoryProvider.overrideWithValue(_FakePlanRepository([])),
        ]),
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
        _host(const LabTrendSection(), [
          labsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lab-trend-card')), findsOneWidget);
      expect(find.text('HbA1c'), findsOneWidget);
    });

    testWidgets('result rows render latest report', (tester) async {
      await tester.pumpWidget(
        _host(const LabResultRowsSection(), [
          labsRepositoryProvider.overrideWithValue(repo),
        ]),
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
        _host(const BlisterStripSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('medicine-blister-strip')), findsOneWidget);
    });

    testWidgets('medicine card renders stock rows and opens stock editor', (
      tester,
    ) async {
      final cardRepo = _FakeMedsRepository(
        stock: [
          MedStockItem(
            medId: 'm1',
            name: '二甲双胍',
            strength: '0.5 g',
            stock: 12,
            total: 30,
            refillAt: DateTime(2026, 6, 20),
          ),
          const MedStockItem(medId: 'm2', name: '氨氯地平'),
        ],
        taper: const TaperData(medId: 'm1', phases: []),
        history: history,
      );
      await tester.pumpWidget(
        _host(const MedicineCardSection(), [
          medsRepositoryProvider.overrideWithValue(cardRepo),
        ]),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(const Key('medicine-card-m1')), findsOneWidget);
      expect(find.byKey(const Key('medicine-card-m2')), findsOneWidget);
      expect(find.text('二甲双胍'), findsOneWidget);
      expect(find.text('余量 12 / 30'), findsOneWidget);
      expect(find.text('余量未设置'), findsOneWidget);
      expect(find.textContaining('补货'), findsOneWidget);

      await tester.tap(find.byKey(const Key('medicine-card-m1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('stock-field-stock')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('stock-field-stock')), '9');
      await tester.ensureVisible(find.byKey(const Key('stock-editor-save')));
      await tester.tap(find.byKey(const Key('stock-editor-save')));
      await tester.pumpAndSettle();
      expect(cardRepo.savedStockId, 'm1');
      expect(cardRepo.savedStockInput?.stock, 9);
    });

    testWidgets('medicine card hides when there is no stock data', (
      tester,
    ) async {
      final emptyRepo = _FakeMedsRepository(
        stock: const [],
        taper: const TaperData(medId: 'm1', phases: []),
        history: history,
      );
      await tester.pumpWidget(
        _host(const MedicineCardSection(), [
          medsRepositoryProvider.overrideWithValue(emptyRepo),
        ]),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Card), findsNothing);
      expect(find.byKey(const Key('medicine-card-m1')), findsNothing);
    });

    testWidgets('taper timeline renders configured phases', (tester) async {
      await tester.pumpWidget(
        _host(const TaperTimelineSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('medicine-taper-timeline')), findsOneWidget);
      expect(find.textContaining('二甲双胍'), findsOneWidget);
    });

    testWidgets('dose history calendar renders monthly aggregation', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const DoseHistoryCalendarSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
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
        _host(const CycleSymptomChipsSection(), [
          cycleRepositoryProvider.overrideWithValue(repo),
        ]),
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
        _host(const CycleSymptomChipsSection(), [
          cycleRepositoryProvider.overrideWithValue(editable),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cramps'));
      await tester.pumpAndSettle();
      expect(editable.updatedId, 'c2');
      expect(editable.updatedInput?.symptoms, ['headache']);
    });

    testWidgets('flow picker reflects latest period flow', (tester) async {
      await tester.pumpWidget(
        _host(const CycleFlowPickerSection(), [
          cycleRepositoryProvider.overrideWithValue(repo),
        ]),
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
        _host(const CycleFlowPickerSection(), [
          cycleRepositoryProvider.overrideWithValue(editable),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('少'));
      await tester.pumpAndSettle();
      expect(editable.updatedId, 'c1');
      expect(editable.updatedInput?.flow, CycleFlow.light);
    });

    testWidgets('phase cards render forecast from actual period events', (
      tester,
    ) async {
      final forecastRepo = _FakeCycleRepository([
        for (var day = 2; day <= 6; day++)
          CycleEntry(
            id: 'phase-period-$day',
            date: DateTime(2026, 6, day),
            type: CycleEntryType.period,
            flow: CycleFlow.medium,
            symptoms: const [],
            predicted: false,
            uncertain: false,
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
      ]);
      await withClock(Clock.fixed(DateTime(2026, 6, 13, 10)), () async {
        await tester.pumpWidget(
          _host(const CyclePhaseCardsSection(), [
            cycleRepositoryProvider.overrideWithValue(forecastRepo),
          ]),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cycle-phase-cards')), findsOneWidget);
        expect(find.text('周期日'), findsOneWidget);
        expect(find.text('第 12 天'), findsOneWidget);
        expect(find.text('周期 28 天'), findsOneWidget);
        expect(find.text('当前阶段'), findsOneWidget);
        expect(find.text('排卵期'), findsOneWidget);
        expect(find.text('下次经期'), findsOneWidget);
        expect(find.text('17 天后'), findsOneWidget);
        expect(find.text('易孕期'), findsOneWidget);
        expect(find.text('今天'), findsOneWidget);
      });
    });

    testWidgets('phase cards hide without actual period data', (tester) async {
      final emptyRepo = _FakeCycleRepository([]);
      await withClock(Clock.fixed(DateTime(2026, 6, 13, 10)), () async {
        await tester.pumpWidget(
          _host(const CyclePhaseCardsSection(), [
            cycleRepositoryProvider.overrideWithValue(emptyRepo),
          ]),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cycle-phase-cards')), findsNothing);
      });
    });

    testWidgets('phase cards survive narrow width, dark theme and large text', (
      tester,
    ) async {
      final forecastRepo = _FakeCycleRepository([
        for (var day = 2; day <= 6; day++)
          CycleEntry(
            id: 'phase-period-$day',
            date: DateTime(2026, 6, day),
            type: CycleEntryType.period,
            flow: CycleFlow.medium,
            symptoms: const [],
            predicted: false,
            uncertain: false,
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
      ]);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await withClock(Clock.fixed(DateTime(2026, 6, 13, 10)), () async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              cycleRepositoryProvider.overrideWithValue(forecastRepo),
            ],
            child: const TestForuiApp(
              themeMode: ThemeMode.dark,
              textScale: 1.3,
              home: Scaffold(
                body: SingleChildScrollView(child: CyclePhaseCardsSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cycle-phase-cards')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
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

  group('create and edit entry points', () {
    testWidgets('empty meal plan creates a plan and enforces 44pt targets', (
      tester,
    ) async {
      final repo = _FakePlanRepository([]);
      await tester.pumpWidget(
        _host(const MealPlanSummarySection(), [
          planRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('meal-plan-empty-card')), findsOneWidget);
      await tester.tap(find.byKey(const Key('meal-plan-create-button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('plan-editor-save')));
      await tester.pumpAndSettle();
      final saveRect = tester.getRect(
        find.byKey(const Key('plan-editor-save')),
      );
      expect(saveRect.height, lessThan(44));

      // The compact button keeps its 36dp visual height while taps in the
      // invisible margin still reach it (HIG 44pt hit target). The top margin
      // sits inside the sheet Column's bounds (the bottom edge is the last
      // child of the scroll content).
      await tester.tapAt(saveRect.topCenter - const Offset(0, 3));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plan-editor-error')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('plan-field-title')), '增肌餐单');
      await tester.enterText(find.byKey(const Key('plan-field-goal')), '增肌');
      await tester.enterText(
        find.byKey(const Key('plan-field-calories')),
        '2500',
      );
      await tester.enterText(find.byKey(const Key('plan-field-days')), '30');
      await tester.enterText(
        find.byKey(const Key('plan-field-meals-per-day')),
        '5',
      );
      await tester.enterText(find.byKey(const Key('plan-field-day')), '2');
      await tester.ensureVisible(find.byKey(const Key('plan-editor-save')));
      await tester.tap(find.byKey(const Key('plan-editor-save')));
      await tester.pumpAndSettle();

      expect(repo.createdInput?.title, '增肌餐单');
      expect(repo.createdInput?.calories, 2500);
      expect(repo.createdInput?.days, 30);
      expect(repo.createdInput?.mealsPerDay, 5);
      expect(find.byKey(const Key('meal-plan-summary-card')), findsOneWidget);
    });

    testWidgets('plan validation shows inline error instead of succeeding', (
      tester,
    ) async {
      final repo = _FakePlanRepository([]);
      await tester.pumpWidget(
        _host(const MealPlanSummarySection(), [
          planRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('meal-plan-create-button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('plan-editor-save')));
      await tester.tap(find.byKey(const Key('plan-editor-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plan-editor-error')), findsOneWidget);
      expect(repo.createdInput, isNull);
    });

    testWidgets('editing and deleting an existing plan writes through', (
      tester,
    ) async {
      final plan = MealPlan(
        id: 'p1',
        title: '旧餐单',
        goal: '减脂',
        calories: 1800,
        days: 14,
        mealsPerDay: 4,
        active: true,
        day: 3,
        tags: const ['旧标签'],
        createdAt: DateTime(2026, 6, 1),
        updatedAt: DateTime(2026, 6, 1),
      );
      final repo = _FakePlanRepository([plan]);
      await tester.pumpWidget(
        _host(const MealPlanSummarySection(), [
          planRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('meal-plan-edit-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('plan-field-title')), '新餐单');
      await tester.enterText(find.byKey(const Key('plan-field-goal')), '');
      await tester.ensureVisible(find.byKey(const Key('plan-editor-save')));
      await tester.tap(find.byKey(const Key('plan-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.updatedId, 'p1');
      expect(repo.updatedInput?.title, '新餐单');
      expect(repo.updatedInput?.goal, isNull);

      await tester.tap(find.byKey(const Key('meal-plan-summary-card')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('plan-editor-delete')));
      await tester.tap(find.byKey(const Key('plan-editor-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('imported-delete-confirm')));
      await tester.pumpAndSettle();
      expect(repo.deletedId, 'p1');
    });

    testWidgets('empty lab timeline creates a report with results', (
      tester,
    ) async {
      final repo = _FakeLabsRepository(
        summaries: const [],
        report: LabReport(
          id: 'empty',
          title: '',
          occurredAt: DateTime(2026, 6, 1),
          results: const [],
          createdAt: DateTime(2026, 6, 1),
          updatedAt: DateTime(2026, 6, 1),
        ),
        trends: const LabTrendData(series: [], total: 0),
      );
      await tester.pumpWidget(
        _host(const LabTimelineSection(), [
          labsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lab-document-timeline')), findsOneWidget);
      await tester.tap(find.byKey(const Key('lab-timeline-add-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('lab-field-title')), '血常规');
      await tester.ensureVisible(
        find.byKey(const Key('lab-add-result-button')),
      );
      await tester.tap(find.byKey(const Key('lab-add-result-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('lab-result-name-0')),
        '血红蛋白',
      );
      await tester.enterText(
        find.byKey(const Key('lab-result-value-0')),
        '135',
      );
      await tester.enterText(find.byKey(const Key('lab-result-unit-0')), 'g/L');
      await tester.enterText(find.byKey(const Key('lab-result-low-0')), '120');
      await tester.enterText(find.byKey(const Key('lab-result-high-0')), '160');
      await tester.ensureVisible(find.byKey(const Key('lab-editor-save')));
      await tester.tap(find.byKey(const Key('lab-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.createdInput?.title, '血常规');
      expect(repo.createdInput?.results?.single.name, '血红蛋白');
      expect(repo.createdInput?.results?.single.value, 135);
      expect(repo.createdInput?.results?.single.low, 120);
      expect(repo.createdInput?.results?.single.high, 160);
    });

    testWidgets('stock slot opens editor and saves stock', (tester) async {
      final repo = _FakeMedsRepository(
        stock: const [
          MedStockItem(medId: 'm1', name: '二甲双胍', stock: 12, total: 30),
        ],
        taper: const TaperData(medId: 'm1', phases: []),
        history: DoseHistoryData(
          month: DateTime(2026, 6),
          days: const [],
          totals: const DoseHistoryTotals(
            taken: 0,
            skipped: 0,
            missed: 0,
            planned: 0,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(const BlisterStripSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const ValueKey<String>('blister-slot-0')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('stock-field-stock')), '9');
      await tester.ensureVisible(find.byKey(const Key('stock-editor-save')));
      await tester.tap(find.byKey(const Key('stock-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.savedStockId, 'm1');
      expect(repo.savedStockInput?.stock, 9);
    });

    testWidgets('taper create and edit flows write through', (tester) async {
      final repo = _FakeMedsRepository(
        stock: const [MedStockItem(medId: 'm1', name: '二甲双胍')],
        taper: const TaperData(medId: 'm1', phases: []),
        history: DoseHistoryData(
          month: DateTime(2026, 6),
          days: const [],
          totals: const DoseHistoryTotals(
            taken: 0,
            skipped: 0,
            missed: 0,
            planned: 0,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(const TaperTimelineSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('medicine-taper-empty-card')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('medicine-taper-add-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('taper-phase-dose-0')), '2');
      await tester.enterText(find.byKey(const Key('taper-phase-unit-0')), '片');
      await tester.enterText(find.byKey(const Key('taper-phase-days-0')), '7');
      await tester.ensureVisible(find.byKey(const Key('taper-editor-save')));
      await tester.tap(find.byKey(const Key('taper-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.savedTaperId, 'm1');
      expect(repo.savedTaperInput?.phases.single.dose, 2);
      expect(repo.savedTaperInput?.phases.single.unit, '片');
      expect(repo.savedTaperInput?.phases.single.days, 7);
    });

    testWidgets('cycle calendar creates and edits an event', (tester) async {
      final entries = [
        CycleEntry(
          id: 'c1',
          date: DateTime(2026, 6, 18),
          type: CycleEntryType.period,
          flow: CycleFlow.medium,
          symptoms: const [],
          predicted: false,
          uncertain: false,
          createdAt: DateTime(2026, 6, 1),
          updatedAt: DateTime(2026, 6, 1),
        ),
      ];
      final repo = _FakeCycleRepository(entries);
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
      await tester.ensureVisible(
        find.byKey(const Key('cycle-calendar-add-button')),
      );
      await tester.tap(find.byKey(const Key('cycle-calendar-add-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cycle-type-symptoms')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('cycle-field-symptoms')),
        'cramps, fatigue',
      );
      await tester.ensureVisible(find.byKey(const Key('cycle-editor-save')));
      await tester.tap(find.byKey(const Key('cycle-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.createdInput?.type, CycleEntryType.symptoms);
      expect(repo.createdInput?.symptoms, ['cramps', 'fatigue']);
    });

    testWidgets('lab report detail edits an existing report', (tester) async {
      final summary = LabReportSummary(
        id: 'r1',
        title: '旧报告',
        occurredAt: DateTime(2026, 6, 1),
        resultCount: 1,
        createdAt: DateTime(2026, 6, 1),
        updatedAt: DateTime(2026, 6, 1),
      );
      final report = LabReport(
        id: 'r1',
        title: '旧报告',
        occurredAt: DateTime(2026, 6, 1),
        results: const [
          LabResult(
            id: 'res1',
            name: '血红蛋白',
            value: 135,
            unit: 'g/L',
            flag: LabResultFlag.normal,
            position: 0,
          ),
        ],
        createdAt: DateTime(2026, 6, 1),
        updatedAt: DateTime(2026, 6, 1),
      );
      final repo = _FakeLabsRepository(
        summaries: [summary],
        report: report,
        trends: const LabTrendData(series: [], total: 0),
      );
      await tester.pumpWidget(
        _host(const LabDocumentRowSection(), [
          labsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lab-document-row')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lab-report-edit-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('lab-field-title')), '新报告');
      await tester.ensureVisible(find.byKey(const Key('lab-editor-save')));
      await tester.tap(find.byKey(const Key('lab-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.updatedId, 'r1');
      expect(repo.updatedInput?.title, '新报告');
      expect(repo.updatedInput?.results.single.name, '血红蛋白');
    });

    testWidgets('existing taper edits through the timeline button', (
      tester,
    ) async {
      final repo = _FakeMedsRepository(
        stock: const [
          MedStockItem(medId: 'm1', name: '二甲双胍', stock: 10, total: 20),
        ],
        taper: TaperData(
          medId: 'm1',
          startDate: DateTime(2026, 6, 1),
          phases: const [
            TaperPhase(dose: 2, unit: '片', days: 7),
            TaperPhase(dose: 1, unit: '片'),
          ],
        ),
        history: DoseHistoryData(
          month: DateTime(2026, 6),
          days: const [],
          totals: const DoseHistoryTotals(
            taken: 0,
            skipped: 0,
            missed: 0,
            planned: 0,
          ),
        ),
      );
      await tester.pumpWidget(
        _host(const TaperTimelineSection(), [
          medsRepositoryProvider.overrideWithValue(repo),
        ]),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('medicine-taper-edit-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('taper-phase-dose-0')), '3');
      await tester.ensureVisible(find.byKey(const Key('taper-editor-save')));
      await tester.tap(find.byKey(const Key('taper-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.savedTaperId, 'm1');
      expect(repo.savedTaperInput?.phases.length, 2);
      expect(repo.savedTaperInput?.phases.first.dose, 3);
    });

    testWidgets('cycle event button opens editor and saves changes', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final repo = _FakeCycleRepository([
        CycleEntry(
          id: 'c1',
          date: today,
          type: CycleEntryType.period,
          flow: CycleFlow.medium,
          symptoms: const [],
          predicted: false,
          uncertain: false,
          createdAt: DateTime(2026, 6, 1),
          updatedAt: DateTime(2026, 6, 1),
        ),
      ]);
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
      await tester.ensureVisible(find.byKey(const Key('cycle-event-c1')));
      await tester.tap(find.byKey(const Key('cycle-event-c1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cycle-flow-heavy')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('cycle-editor-save')));
      await tester.tap(find.byKey(const Key('cycle-editor-save')));
      await tester.pumpAndSettle();
      expect(repo.updatedId, 'c1');
      expect(repo.updatedInput?.flow, CycleFlow.heavy);
      expect(repo.updatedInput?.date, today);
    });

    testWidgets(
      'plan editor renders in dark mode at 1.3 text scale on a phone',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = _FakePlanRepository([]);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [planRepositoryProvider.overrideWithValue(repo)],
            child: const TestForuiApp(
              themeMode: ThemeMode.dark,
              textScale: 1.3,
              home: Scaffold(
                body: SingleChildScrollView(child: MealPlanSummarySection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('meal-plan-create-button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('plan-editor-save')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
