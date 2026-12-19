// Simulated repository fakes for the health-extension component captures.
//
// Every list is authored non-empty so the plugin showcase pages render their
// populated state instead of hidden/empty components.
import 'package:fpdart/fpdart.dart';
import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/domain/entities/extensions/lab_report.dart';
import 'package:luminous/features/record/domain/entities/extensions/meal_plan.dart';
import 'package:luminous/features/record/domain/entities/extensions/med_stock.dart';
import 'package:luminous/features/record/domain/repositories/cycle.dart';
import 'package:luminous/features/record/domain/repositories/labs.dart';
import 'package:luminous/features/record/domain/repositories/meds.dart';
import 'package:luminous/features/record/domain/repositories/plan.dart';
import 'package:luminous/shared/domain/failure.dart';

final _createdAt = DateTime(2026, 6, 1);

class SimulatedPlanRepository implements PlanRepository {
  const SimulatedPlanRepository();

  static final _plan = MealPlan(
    id: 'plan-active',
    title: '12 周减脂餐单 · 第 2 周',
    goal: '减脂',
    subtitle: '高蛋白、低精制碳水',
    calories: 1800,
    days: 14,
    mealsPerDay: 4,
    proteinG: 130,
    carbsG: 180,
    fatG: 55,
    tags: const ['高蛋白', '控糖', '易执行'],
    difficulty: '中等',
    active: true,
    day: 5,
    createdAt: _createdAt,
    updatedAt: _createdAt,
  );

  @override
  TaskEither<LucentFailure, MealPlanListData> listPlans({
    bool? active,
    int? limit,
  }) => TaskEither.right(MealPlanListData(items: [_plan], total: 1));

  @override
  TaskEither<LucentFailure, MealPlan> createPlan(CreateMealPlanInput input) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, MealPlan> getPlan(String id) =>
      TaskEither.right(_plan);

  @override
  TaskEither<LucentFailure, MealPlan> updatePlan(
    String id,
    UpdateMealPlanInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deletePlan(String id) =>
      throw UnimplementedError();
}

class SimulatedLabsRepository implements LabsRepository {
  const SimulatedLabsRepository();

  static final _summaries = <LabReportSummary>[
    LabReportSummary(
      id: 'lab-3',
      title: '6 月复查 · 血脂与糖化',
      type: 'lab',
      lab: '市一医院',
      occurredAt: DateTime(2026, 6, 18),
      source: '手动录入',
      resultCount: 4,
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    LabReportSummary(
      id: 'lab-2',
      title: '3 月随访 · 血脂',
      type: 'lab',
      lab: '市一医院',
      occurredAt: DateTime(2026, 3, 12),
      source: '手动录入',
      resultCount: 4,
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    LabReportSummary(
      id: 'lab-1',
      title: '1 月体检 · 基础指标',
      type: 'lab',
      lab: '体检中心',
      occurredAt: DateTime(2026, 1, 8),
      source: '手动录入',
      resultCount: 4,
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
  ];

  static final _report = LabReport(
    id: 'lab-3',
    title: '6 月复查 · 血脂与糖化',
    type: 'lab',
    lab: '市一医院',
    occurredAt: DateTime(2026, 6, 18),
    note: '建议 3 个月后复查糖化血红蛋白',
    source: '手动录入',
    results: const [
      LabResult(
        id: 'r1',
        name: '糖化血红蛋白 HbA1c',
        value: 6.1,
        unit: '%',
        low: 4,
        high: 6,
        flag: LabResultFlag.high,
        position: 0,
      ),
      LabResult(
        id: 'r2',
        name: '低密度脂蛋白 LDL-C',
        value: 3.4,
        unit: 'mmol/L',
        low: 0,
        high: 3.4,
        flag: LabResultFlag.normal,
        position: 1,
      ),
      LabResult(
        id: 'r3',
        name: '高密度脂蛋白 HDL-C',
        value: 1.3,
        unit: 'mmol/L',
        low: 1.0,
        high: 1.8,
        flag: LabResultFlag.normal,
        position: 2,
      ),
      LabResult(
        id: 'r4',
        name: '空腹血糖',
        value: 5.6,
        unit: 'mmol/L',
        low: 3.9,
        high: 6.1,
        flag: LabResultFlag.normal,
        position: 3,
      ),
    ],
    createdAt: _createdAt,
    updatedAt: _createdAt,
  );

  static final _trends = LabTrendData(
    series: [
      LabTrendSeries(
        name: '糖化血红蛋白 HbA1c',
        unit: '%',
        points: [
          LabTrendPoint(
            reportId: 'lab-1',
            occurredAt: DateTime(2026, 1, 8),
            value: 5.8,
            flag: LabResultFlag.normal,
            low: 4,
            high: 6,
          ),
          LabTrendPoint(
            reportId: 'lab-2',
            occurredAt: DateTime(2026, 3, 12),
            value: 6.2,
            flag: LabResultFlag.high,
            low: 4,
            high: 6,
            delta: 0.4,
            deltaPct: 6.9,
          ),
          LabTrendPoint(
            reportId: 'lab-3',
            occurredAt: DateTime(2026, 6, 18),
            value: 6.1,
            flag: LabResultFlag.high,
            low: 4,
            high: 6,
            delta: -0.1,
            deltaPct: -1.6,
          ),
        ],
      ),
      LabTrendSeries(
        name: 'Systolic',
        unit: 'mmHg',
        points: [
          LabTrendPoint(
            reportId: 'lab-1',
            occurredAt: DateTime(2026, 1, 8),
            value: 124,
            flag: LabResultFlag.normal,
            low: 90,
            high: 130,
          ),
          LabTrendPoint(
            reportId: 'lab-2',
            occurredAt: DateTime(2026, 3, 12),
            value: 120,
            flag: LabResultFlag.normal,
            low: 90,
            high: 130,
            delta: -4,
            deltaPct: -3.2,
          ),
          LabTrendPoint(
            reportId: 'lab-3',
            occurredAt: DateTime(2026, 6, 18),
            value: 118,
            flag: LabResultFlag.normal,
            low: 90,
            high: 130,
            delta: -2,
            deltaPct: -1.7,
          ),
        ],
      ),
    ],
    total: 2,
  );

  @override
  TaskEither<LucentFailure, LabReportListData> listLabs({
    DateTime? from,
    DateTime? to,
    int? limit,
  }) => TaskEither.right(
    LabReportListData(items: _summaries, total: _summaries.length),
  );

  @override
  TaskEither<LucentFailure, LabReport> getLab(String id) =>
      TaskEither.right(_report);

  @override
  TaskEither<LucentFailure, LabTrendData> listLabTrends({
    DateTime? from,
    DateTime? to,
    String? name,
    int? limit,
  }) => TaskEither.right(_trends);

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

class SimulatedMedsRepository implements MedsRepository {
  const SimulatedMedsRepository();

  static const _stock = <MedStockItem>[
    MedStockItem(
      medId: 'med-1',
      name: '二甲双胍缓释片',
      strength: '0.5 g',
      stock: 18,
      total: 30,
    ),
    MedStockItem(
      medId: 'med-2',
      name: '苯磺酸氨氯地平片',
      strength: '5 mg',
      stock: 7,
      total: 14,
    ),
    MedStockItem(
      medId: 'med-3',
      name: '阿托伐他汀钙片',
      strength: '20 mg',
      stock: 24,
      total: 28,
    ),
    MedStockItem(
      medId: 'med-4',
      name: '甲钴胺片',
      strength: '0.5 mg',
      stock: 15,
      total: 20,
    ),
    MedStockItem(
      medId: 'med-5',
      name: '骨化三醇软胶囊',
      strength: '0.25 μg',
      stock: 10,
      total: 14,
    ),
  ];

  static final _taper = TaperData(
    medId: 'med-1',
    startDate: DateTime(2026, 6, 1),
    phases: [
      TaperPhase(
        dose: 2,
        unit: '片',
        days: 7,
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 7),
      ),
      TaperPhase(
        dose: 1.5,
        unit: '片',
        days: 7,
        startDate: DateTime(2026, 6, 8),
        endDate: DateTime(2026, 6, 14),
      ),
      TaperPhase(
        dose: 1,
        unit: '片',
        startDate: DateTime(2026, 6, 15),
      ),
    ],
  );

  @override
  TaskEither<LucentFailure, MedStockListData> listStock() =>
      TaskEither.right(const MedStockListData(items: _stock));

  @override
  TaskEither<LucentFailure, TaperData> getTaper(String medId) =>
      TaskEither.right(_taper);

  @override
  TaskEither<LucentFailure, DoseHistoryData> getDoseHistory(DateTime month) {
    final m = DateTime(month.year, month.month);
    final days = <DoseHistoryDay>[
      for (var day = 1; day <= 18; day++)
        DoseHistoryDay(
          date: DateTime(m.year, m.month, day),
          taken: day == 4 || day == 11 ? 1 : (day == 15 ? 0 : 2),
          skipped: day == 15 ? 1 : 0,
          missed: day == 4 || day == 11 ? 1 : 0,
          planned: 2,
        ),
    ];
    return TaskEither.right(
      DoseHistoryData(
        month: m,
        days: days,
        totals: const DoseHistoryTotals(
          taken: 31,
          skipped: 1,
          missed: 2,
          planned: 36,
        ),
        adherence: 31 / 34,
      ),
    );
  }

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

class SimulatedCycleRepository implements CycleRepository {
  const SimulatedCycleRepository();

  @override
  TaskEither<LucentFailure, CycleListData> listCycle({
    required DateTime from,
    required DateTime to,
    int? limit,
  }) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final entries = <CycleEntry>[
      for (var day = 2; day <= 6; day++)
        CycleEntry(
          id: 'cycle-period-$day',
          date: DateTime(month.year, month.month, day),
          type: CycleEntryType.period,
          flow: day == 3 ? CycleFlow.heavy : CycleFlow.medium,
          symptoms: day == 3 ? const ['cramps'] : const [],
          predicted: false,
          uncertain: false,
          createdAt: _createdAt,
          updatedAt: _createdAt,
        ),
      CycleEntry(
        id: 'cycle-fertile',
        date: DateTime(month.year, month.month, 15),
        type: CycleEntryType.fertile,
        symptoms: const [],
        predicted: false,
        uncertain: true,
        createdAt: _createdAt,
        updatedAt: _createdAt,
      ),
      CycleEntry(
        id: 'cycle-symptoms',
        date: DateTime(month.year, month.month, 18),
        type: CycleEntryType.symptoms,
        symptoms: const ['cramps', 'fatigue', 'headache'],
        predicted: false,
        uncertain: false,
        createdAt: _createdAt,
        updatedAt: _createdAt,
      ),
      CycleEntry(
        id: 'cycle-intimacy',
        date: DateTime(month.year, month.month, 20),
        type: CycleEntryType.intimacy,
        symptoms: const [],
        predicted: false,
        uncertain: false,
        createdAt: _createdAt,
        updatedAt: _createdAt,
      ),
      CycleEntry(
        id: 'cycle-predicted',
        date: DateTime(month.year, month.month, 28),
        type: CycleEntryType.period,
        flow: CycleFlow.light,
        symptoms: const [],
        predicted: true,
        uncertain: false,
        createdAt: _createdAt,
        updatedAt: _createdAt,
      ),
    ];
    return TaskEither.right(
      CycleListData(items: entries, total: entries.length),
    );
  }

  @override
  TaskEither<LucentFailure, CycleEntry> createCycle(CreateCycleInput input) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, CycleEntry> getCycle(String id) =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, CycleEntry> updateCycle(
    String id,
    UpdateCycleInput input,
  ) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> deleteCycle(String id) =>
      throw UnimplementedError();
}
