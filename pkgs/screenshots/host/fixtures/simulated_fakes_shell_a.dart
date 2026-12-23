// Simulated repository fakes for the five-tab shell screenshot run.
//
// Every value below is authored for layout capture: all list fields are
// non-empty and every observed metric is `observed`, so the tab pages render
// their populated state instead of an empty or signed-out placeholder.
import 'package:clock/clock.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/entities/trend_aggregate.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';
import 'package:luminous/features/review/domain/entities/dashboard.dart';
import 'package:luminous/features/review/domain/repositories/dashboard.dart';
import 'package:luminous/features/today/domain/entities/dashboard.dart';
import 'package:luminous/features/today/domain/repositories/dashboard.dart';
import 'package:luminous/shared/domain/failure.dart';

// ---------------------------------------------------------------------------
// Today
// ---------------------------------------------------------------------------

/// Simulated [TodayRepository] backing the Today tab capture.
class SimulatedTodayRepository implements TodayRepository {
  const SimulatedTodayRepository();

  @override
  TaskEither<LucentFailure, TodayDashboard> fetchDashboard() =>
      TaskEither.right(_dashboard);

  @override
  Future<TodayDashboard> get signedOutDashboard => Future.value(_dashboard);

  static const _windowStart = '2026-06-18T00:00:00+08:00';
  static const _windowEnd = '2026-06-18T23:59:59+08:00';

  static TodayObservedMetric _metric({
    required double value,
    required int observedCount,
    required int expectedCount,
  }) => TodayObservedMetric(
    value: value,
    state: TodayObservedMetricState.observed,
    coverage: TodayObservedMetricCoverage.sufficient,
    sources: const <TodayObservedMetricSource>[
      TodayObservedMetricSource.manual,
      TodayObservedMetricSource.reminderPlan,
    ],
    observedCount: observedCount,
    expectedCount: expectedCount,
    windowStart: _windowStart,
    windowEnd: _windowEnd,
  );

  static final _dashboard = TodayDashboard(
    user: const TodayUserSnapshot(
      moment: TodayDayMoment.morning,
      hasUnreadNotifications: true,
      updatedAtLabel: '08:40',
    ),
    water: TodayWaterSummary(
      targetCount: 8,
      observedMetric: _metric(value: 750, observedCount: 3, expectedCount: 8),
    ),
    medication: TodayMedicationSummary(
      medicineCount: 3,
      pendingCount: 1,
      nextDoseTimeLabel: '12:30',
      nextMedicineName: '苯磺酸氨氯地平片',
      observedMetric: _metric(value: 2, observedCount: 2, expectedCount: 3),
    ),
    vitals: <TodayVitalSummary>[
      TodayVitalSummary(
        type: TodayVitalType.heartRate,
        valueLabel: '72 次/分',
        observedMetric: _metric(value: 72, observedCount: 1, expectedCount: 1),
      ),
      TodayVitalSummary(
        type: TodayVitalType.bloodPressure,
        valueLabel: '118/76 mmHg',
        observedMetric: _metric(value: 118, observedCount: 2, expectedCount: 2),
      ),
      TodayVitalSummary(
        type: TodayVitalType.sleep,
        valueLabel: '7.2 小时',
        observedMetric: _metric(value: 7.2, observedCount: 1, expectedCount: 1),
      ),
    ],
    mealSuggestion: const TodayMealSuggestion(
      type: TodayMealSuggestionType.highProteinBalancedLunch,
    ),
    environment: const TodayEnvironmentSummary(
      signals: <TodayEnvironmentSignal>[
        TodayEnvironmentSignal(
          type: TodayEnvironmentSignalType.pollen,
          level: TodayEnvironmentLevel.medium,
        ),
        TodayEnvironmentSignal(
          type: TodayEnvironmentSignalType.uv,
          level: TodayEnvironmentLevel.low,
        ),
      ],
    ),
    lumiSuggestion: const TodayLumiSuggestion(
      type: TodayLumiSuggestionType.pollenProtection,
    ),
  );
}

// ---------------------------------------------------------------------------
// Record dashboard
// ---------------------------------------------------------------------------

/// Simulated [RecordRepository] backing the Record tab capture.
class SimulatedRecordRepository implements RecordRepository {
  const SimulatedRecordRepository();

  @override
  TaskEither<LucentFailure, RecordDashboard> fetchDashboard(
    DateTime selectedDate, {
    RecordEntryType? filterType,
  }) => TaskEither.right(dashboardFor(selectedDate, filterType: filterType));

  @override
  Future<RecordDashboard> signedOutDashboard(
    DateTime selectedDate, {
    RecordEntryType? filterType,
  }) => Future.value(dashboardFor(selectedDate, filterType: filterType));

  static RecordDashboard dashboardFor(
    DateTime selectedDate, {
    RecordEntryType? filterType,
  }) => RecordDashboard(
    selectedDate: selectedDate,
    selectedDay: selectedDate.day,
    monthDays: _monthDays,
    quickActions: _quickActions,
    summary: const RecordDaySummary(items: _summaryItems),
    filters: _filtersFor(filterType),
    timeline: _timelineFor(filterType),
    trends: _trends,
  );

  static const _activeTypes = <RecordEntryType>{
    RecordEntryType.meal,
    RecordEntryType.vitals,
    RecordEntryType.water,
    RecordEntryType.medication,
    RecordEntryType.sleep,
    RecordEntryType.note,
  };

  static final _monthDays = <RecordCalendarDay>[
    ...List<RecordCalendarDay>.generate(
      4,
      (index) => RecordCalendarDay(
        day: 27 + index,
        inMonth: false,
        selected: false,
        markers: const <SemanticColor>[],
      ),
    ),
    ...List<RecordCalendarDay>.generate(30, (index) {
      final day = index + 1;
      final marked =
          day <= 12 || day == 14 || day == 15 || day == 17 || day == 18;
      return RecordCalendarDay(
        day: day,
        inMonth: true,
        selected: day == 18,
        markers: marked
            ? const <SemanticColor>[SemanticColor.primary]
            : const <SemanticColor>[],
        hasAlert: day == 15,
      );
    }),
  ];

  static const _quickActions = <RecordQuickAction>[
    RecordQuickAction(
      type: RecordEntryType.meal,
      iconName: 'utensils',
      titleKey: RecordCopyKey.typeMeal,
      subtitleKey: RecordCopyKey.summaryTimesUnit,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordQuickAction(
      type: RecordEntryType.water,
      iconName: 'droplets',
      titleKey: RecordCopyKey.typeWater,
      subtitleKey: RecordCopyKey.summaryMlUnit,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordQuickAction(
      type: RecordEntryType.vitals,
      iconName: 'heart-pulse',
      titleKey: RecordCopyKey.typeVitals,
      subtitleKey: RecordCopyKey.summaryLatestVitalTitle,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordQuickAction(
      type: RecordEntryType.medication,
      iconName: 'tablets',
      titleKey: RecordCopyKey.typeMedication,
      subtitleKey: RecordCopyKey.summaryRecorded,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordQuickAction(
      type: RecordEntryType.sleep,
      iconName: 'moon-star',
      titleKey: RecordCopyKey.typeSleep,
      subtitleKey: RecordCopyKey.summaryRecorded,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordQuickAction(
      type: RecordEntryType.note,
      iconName: 'file-text',
      titleKey: RecordCopyKey.typeNote,
      subtitleKey: RecordCopyKey.summaryRecorded,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
  ];

  static const _summaryItems = <RecordSummaryItem>[
    RecordSummaryItem(
      type: RecordEntryType.water,
      iconName: 'droplets',
      titleKey: RecordCopyKey.summaryWaterTitle,
      value: '1500',
      unitKey: RecordCopyKey.summaryMlUnit,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordSummaryItem(
      type: RecordEntryType.sleep,
      iconName: 'moon-star',
      titleKey: RecordCopyKey.typeSleep,
      value: '7.2',
      unitKey: RecordCopyKey.summaryTimesUnit,
      detailKey: RecordCopyKey.summaryNormal,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
    RecordSummaryItem(
      type: RecordEntryType.vitals,
      iconName: 'heart-pulse',
      titleKey: RecordCopyKey.summaryLatestVitalTitle,
      value: '118/76',
      detailKey: RecordCopyKey.summaryNormal,
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
    ),
  ];

  static const _filters = <RecordFilter>[
    RecordFilter(
      type: RecordEntryType.meal,
      titleKey: RecordCopyKey.typeMeal,
      iconName: 'utensils',
      accent: SemanticColor.primary,
      selected: true,
    ),
    RecordFilter(
      type: RecordEntryType.water,
      titleKey: RecordCopyKey.typeWater,
      iconName: 'droplets',
      accent: SemanticColor.primary,
      selected: true,
    ),
    RecordFilter(
      type: RecordEntryType.vitals,
      titleKey: RecordCopyKey.typeVitals,
      iconName: 'heart-pulse',
      accent: SemanticColor.primary,
      selected: true,
    ),
    RecordFilter(
      type: RecordEntryType.medication,
      titleKey: RecordCopyKey.typeMedication,
      iconName: 'tablets',
      accent: SemanticColor.primary,
      selected: true,
    ),
    RecordFilter(
      type: RecordEntryType.sleep,
      titleKey: RecordCopyKey.typeSleep,
      iconName: 'moon-star',
      accent: SemanticColor.primary,
      selected: true,
    ),
    RecordFilter(
      type: RecordEntryType.note,
      titleKey: RecordCopyKey.typeNote,
      iconName: 'file-text',
      accent: SemanticColor.primary,
      selected: true,
    ),
  ];

  static List<RecordFilter> _filtersFor(RecordEntryType? filterType) => _filters
      .map(
        (filter) => RecordFilter(
          type: filter.type,
          titleKey: filter.titleKey,
          iconName: filter.iconName,
          accent: filter.accent,
          selected: filterType == null || filter.type == filterType,
          locked: filter.locked,
        ),
      )
      .toList(growable: false);

  static const _timeline = <RecordTimelineEntry>[
    RecordTimelineEntry(
      time: '07:40',
      type: RecordEntryType.meal,
      iconName: 'utensils',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.timelineMealLunch,
      value: '早餐：燕麦牛奶',
      unitKey: RecordCopyKey.summaryTimesUnit,
      detailKey: RecordCopyKey.timelineMealNutrition,
      badgeKey: RecordCopyKey.timelineAiBadge,
      trailingIconName: 'chevron-right',
    ),
    RecordTimelineEntry(
      time: '08:05',
      type: RecordEntryType.vitals,
      iconName: 'heart-pulse',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.timelineBloodPressure,
      value: '晨起血压 118/76',
      detailKey: RecordCopyKey.timelineBloodPressureDetail,
      badgeKey: RecordCopyKey.summaryNormal,
      trailingIconName: 'chevron-right',
    ),
    RecordTimelineEntry(
      time: '08:30',
      type: RecordEntryType.medication,
      iconName: 'tablets',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.timelineMedicationName,
      value: '服药：苯磺酸氨氯地平片',
      unitKey: RecordCopyKey.summaryTimesUnit,
      detailKey: RecordCopyKey.timelineMedicationDetail,
      trailingIconName: 'circle-check',
    ),
    RecordTimelineEntry(
      time: '10:15',
      type: RecordEntryType.water,
      iconName: 'droplets',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.typeWater,
      value: '250',
      unitKey: RecordCopyKey.summaryMlUnit,
      detailKey: RecordCopyKey.timelineWaterProgress,
      trailingIconName: 'chevron-right',
    ),
    RecordTimelineEntry(
      time: '12:45',
      type: RecordEntryType.meal,
      iconName: 'utensils',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.timelineMealLunch,
      value: '午餐：杂粮饭配清蒸鲈鱼',
      detailKey: RecordCopyKey.timelineMealNutrition,
      badgeKey: RecordCopyKey.timelineManualBadge,
      trailingIconName: 'ellipsis',
    ),
    RecordTimelineEntry(
      time: '23:10',
      type: RecordEntryType.sleep,
      iconName: 'moon-star',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.timelineSleepRecord,
      value: '7.2',
      unitKey: RecordCopyKey.summaryTimesUnit,
      detailKey: RecordCopyKey.timelineSleepDetail,
      badgeKey: RecordCopyKey.summaryNormal,
      trailingIconName: 'chevron-right',
    ),
    RecordTimelineEntry(
      time: '16:20',
      type: RecordEntryType.note,
      iconName: 'file-text',
      accent: SemanticColor.primary,
      softColor: SemanticColor.neutral,
      titleKey: RecordCopyKey.typeNote,
      value: '午后轻微头胀，休息后缓解',
      trailingIconName: 'chevron-right',
    ),
  ];

  static List<RecordTimelineEntry> _timelineFor(RecordEntryType? filterType) {
    final timeline = _timeline.where(
      (entry) => _activeTypes.contains(entry.type),
    );
    if (filterType == null || !_activeTypes.contains(filterType)) {
      return timeline.toList(growable: false);
    }
    return timeline
        .where((entry) => entry.type == filterType)
        .toList(growable: false);
  }

  static const _trends = <RecordTrend>[
    RecordTrend(
      kind: RecordTrendKind.bloodSugar,
      titleKey: RecordCopyKey.trendBloodSugarTitle,
      rangeKey: RecordCopyKey.range7Days,
      color: SemanticColor.primary,
      secondaryColor: SemanticColor.info,
      points: <double>[112, 118, 115, 121, 117, 119, 118],
      secondaryPoints: <double>[74, 71, 76, 73, 70, 72, 71],
      legendKey: RecordCopyKey.trendBloodSugarLegend,
    ),
    RecordTrend(
      kind: RecordTrendKind.hydration,
      titleKey: RecordCopyKey.trendHydrationTitle,
      rangeKey: RecordCopyKey.range30Days,
      color: SemanticColor.info,
      points: <double>[1200, 1400, 1650, 1500, 1750, 1600, 1500],
      bars: <double>[1200, 1400, 1650, 1500, 1750, 1600, 1500],
      legendKey: RecordCopyKey.summaryWaterTitle,
    ),
  ];
}

// ---------------------------------------------------------------------------
// Daily record
// ---------------------------------------------------------------------------

/// Simulated [DailyRecordRepository]: reads return an authored daily record,
/// writes report success.
class SimulatedDailyRecordRepository implements DailyRecordRepository {
  const SimulatedDailyRecordRepository();

  static const _createdAt = '2026-06-18T07:40:00+08:00';

  static const _records = <DailyRecordItem>[
    DailyRecordItem(
      id: 'dr_2026_06_18',
      kind: DailyRecordKind.meal,
      occurredAt: '2026-06-18T07:40:00+08:00',
      occurredTime: '07:40',
      title: '早餐',
      value: '燕麦牛奶配水煮蛋',
      unit: '份',
      note: '蛋白质约 18 g',
      source: 'manual',
      payload: <String, dynamic>{'meal': 'oatmeal_milk', 'calories': 420},
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    DailyRecordItem(
      id: 'dr_2026_06_18_bp',
      kind: DailyRecordKind.vital,
      occurredAt: '2026-06-18T08:05:00+08:00',
      occurredTime: '08:05',
      title: '晨起血压',
      value: '118/76',
      unit: 'mmHg',
      source: 'manual',
      payload: <String, dynamic>{'systolic': 118, 'diastolic': 76},
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    DailyRecordItem(
      id: 'dr_2026_06_18_med',
      kind: DailyRecordKind.note,
      occurredAt: '2026-06-18T08:30:00+08:00',
      occurredTime: '08:30',
      title: '服药',
      value: '苯磺酸氨氯地平片 5 mg',
      unit: '片',
      source: 'reminder',
      payload: <String, dynamic>{'medicine': 'amlodipine', 'dose': '5mg'},
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    DailyRecordItem(
      id: 'dr_2026_06_18_meal_analysed',
      kind: DailyRecordKind.meal,
      occurredAt: '2026-06-18T12:30:00+08:00',
      occurredTime: '12:30',
      title: '午餐',
      source: 'manual',
      payload: <String, dynamic>{
        'mealAnalysis': <String, dynamic>{
          'version': 2,
          'analysisStatus': 'analyzed',
          'analyzedAt': '2026-06-18T04:35:00.000Z',
          'sourceRevision': 1,
          'model': 'vision-model',
          'promptVersion': 'meal-analysis.v2',
          'locale': 'zh-CN',
          'failureReason': null,
          'calorieRange': <String, dynamic>{
            'min': 500,
            'max': 800,
            'unit': 'kcal',
            'bucket': 'medium',
          },
          'macros': <String, dynamic>{
            'carbsG': 60.0,
            'proteinG': 28.0,
            'fatG': 18.0,
            'fiberG': 4.0,
          },
          'dishes': <dynamic>[
            <String, dynamic>{'name': '杂粮饭配清蒸鲈鱼', 'source': 'model'},
          ],
          'items': <dynamic>[
            <String, dynamic>{
              'rank': 0,
              'kind': 'protein',
              'polarity': 'good',
              'headline': '优质蛋白',
              'detail': '清蒸鲈鱼提供优质蛋白',
            },
          ],
          'facets': <String, dynamic>{'protein': 'good'},
        },
      },
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    DailyRecordItem(
      id: 'dr_2026_06_18_sleep',
      kind: DailyRecordKind.sleep,
      occurredAt: '2026-06-18T06:30:00+08:00',
      occurredTime: '06:30',
      source: 'health_platform',
      payload: <String, dynamic>{
        'durationMinutes': 450,
        'sleepType': 'nightSleep',
        'startedAt': '2026-06-17T23:00:00+08:00',
        'endedAt': '2026-06-18T06:30:00+08:00',
        'quality': 'good',
        'sleepStages': <dynamic>[
          <String, dynamic>{
            'stage': 'awake',
            'startAt': '2026-06-17T23:00:00+08:00',
            'endAt': '2026-06-17T23:15:00+08:00',
          },
          <String, dynamic>{
            'stage': 'light',
            'startAt': '2026-06-17T23:15:00+08:00',
            'endAt': '2026-06-18T01:30:00+08:00',
          },
          <String, dynamic>{
            'stage': 'deep',
            'startAt': '2026-06-18T01:30:00+08:00',
            'endAt': '2026-06-18T03:30:00+08:00',
          },
          <String, dynamic>{
            'stage': 'rem',
            'startAt': '2026-06-18T03:30:00+08:00',
            'endAt': '2026-06-18T04:30:00+08:00',
          },
          <String, dynamic>{
            'stage': 'light',
            'startAt': '2026-06-18T04:30:00+08:00',
            'endAt': '2026-06-18T06:15:00+08:00',
          },
          <String, dynamic>{
            'stage': 'awake',
            'startAt': '2026-06-18T06:15:00+08:00',
            'endAt': '2026-06-18T06:30:00+08:00',
          },
        ],
      },
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
    DailyRecordItem(
      id: 'dr_2026_06_18_run',
      kind: DailyRecordKind.activity,
      occurredAt: '2026-06-18T18:00:00+08:00',
      occurredTime: '18:00',
      title: '傍晚跑步',
      value: '5.2',
      unit: 'km',
      source: 'manual',
      payload: <String, dynamic>{
        'activityType': 'distance',
        'value': 5.2,
        'unit': 'km',
      },
      createdAt: _createdAt,
      updatedAt: _createdAt,
    ),
  ];

  @override
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) => TaskEither.right(
    DailyRecordListData(items: _records, total: _records.length),
  );

  @override
  TaskEither<LucentFailure, DailyRecordSummaryData> fetchSummary(String date) =>
      TaskEither.right(
        const DailyRecordSummaryData(
          summaries: <DailyRecordSummary>[
            DailyRecordSummary(
              kind: DailyRecordKind.meal,
              count: 3,
              latest: _records0,
            ),
            DailyRecordSummary(
              kind: DailyRecordKind.vital,
              count: 2,
              latest: _records1,
            ),
            DailyRecordSummary(kind: DailyRecordKind.water, count: 6),
            DailyRecordSummary(kind: DailyRecordKind.sleep, count: 1),
          ],
        ),
      );
  @override
  TaskEither<LucentFailure, DailyRecordItem> get(String id) =>
      TaskEither.right(_records.first);

  @override
  TaskEither<LucentFailure, DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  ) => TaskEither.right(
    DailyRecordAttachmentInput(
      objectKey: 'simulated/2026-06-18/meal-01.jpg',
      bucket: 'luminous-simulated',
      provider: 'local',
      fileName: input.fileName ?? 'meal-01.jpg',
      contentType: input.contentType,
      sizeBytes: input.sizeBytes,
      width: 1080,
      height: 1440,
      publicUrl: 'https://cdn.example.invalid/simulated/meal-01.jpg',
    ),
  );

  @override
  TaskEither<LucentFailure, DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  }) => TaskEither.right(
    DailyRecordCandidateResult(
      locale: 'zh-CN',
      generatedAt: _createdAt,
      confirmationHint: '确认后写入当日记录',
      items: <DailyRecordCandidateItem>[
        DailyRecordCandidateItem(
          kind: DailyRecordKind.water,
          occurredAt: occurredAt,
          title: '饮水',
          value: '250',
          unit: 'ml',
          rationale: '文本中出现饮品容量，按 250 ml 一条候选。',
        ),
        DailyRecordCandidateItem(
          kind: DailyRecordKind.symptom,
          occurredAt: occurredAt,
          title: '头胀',
          note: text,
          rationale: '文本描述身体感受，归为症状记录。',
        ),
      ],
    ),
  );

  @override
  TaskEither<LucentFailure, DailyRecordItem> create(
    DailyRecordCreateInput input,
  ) => TaskEither.right(_itemFor(input));

  @override
  TaskEither<LucentFailure, DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  ) => TaskEither.right(_records.first);

  @override
  TaskEither<LucentFailure, void> delete(String id) => TaskEither.right(null);

  static DailyRecordItem _itemFor(DailyRecordCreateInput input) =>
      DailyRecordItem(
        id: 'dr_2026_06_18',
        kind: input.kind,
        occurredAt: input.occurredAt,
        occurredTime: input.occurredTime,
        title: input.title,
        value: input.value,
        unit: input.unit,
        note: input.note,
        source: 'simulated',
        payload: input.payload,
        createdAt: _createdAt,
        updatedAt: _createdAt,
      );
}

/// Simulated [DailyRecordTrendRepository] backing the signed-in Record tab
/// capture (inline mini trend card).
///
/// The report always ends on the selected capture date and keeps the server
/// contract: eight kinds in canonical order, gap days as `value=null`, a
/// deliberate `<2` coverage category (symptom) so the grey insufficient state
/// is visible, and non-null previous-window means/deltas for the footer stats.
class SimulatedDailyRecordTrendRepository
    implements DailyRecordTrendRepository {
  const SimulatedDailyRecordTrendRepository();

  static const _order = <DailyRecordKind>[
    DailyRecordKind.symptom,
    DailyRecordKind.water,
    DailyRecordKind.meal,
    DailyRecordKind.sleep,
    DailyRecordKind.mood,
    DailyRecordKind.note,
    DailyRecordKind.vital,
    DailyRecordKind.activity,
  ];

  static const _weekPatterns = <DailyRecordKind, List<double?>>{
    DailyRecordKind.water: <double?>[1180, 1420, 1300, 1560, null, 1680, 1500],
    DailyRecordKind.meal: <double?>[2, 2, 3, 1, 2, 2, 2],
    DailyRecordKind.sleep: <double?>[7.4, 7.1, 6.8, 7.8, 7.2, 6.9, 7.6],
    DailyRecordKind.mood: <double?>[1, 2, 1, 2, 1, null, 2],
    DailyRecordKind.note: <double?>[1, null, 1, null, 2, 1, null],
    DailyRecordKind.vital: <double?>[1, 1, 2, 1, null, 1, 1],
    DailyRecordKind.activity: <double?>[1, null, null, 1, 1, null, 1],
  };

  @override
  TaskEither<LucentFailure, RecordTrendReport> fetchTrends({
    required DateTime date,
    required RecordTrendPeriod period,
  }) =>
      TaskEither.right(simulatedRecordTrendReport(date: date, period: period));
}

/// Builds the populated trend report for [date] and [period].
RecordTrendReport simulatedRecordTrendReport({
  required DateTime date,
  required RecordTrendPeriod period,
}) {
  final end = DateTime(date.year, date.month, date.day);
  final total = period.days;
  final start = DateTime(end.year, end.month, end.day - (total - 1));
  final previousEnd = DateTime(start.year, start.month, start.day - 1);
  final previousStart = DateTime(
    previousEnd.year,
    previousEnd.month,
    previousEnd.day - (total - 1),
  );

  List<double?> valuesFor(DailyRecordKind kind) {
    if (kind == DailyRecordKind.symptom) {
      // One recorded day only: exercises the grey "<2 days" category state.
      return List<double?>.generate(
        total,
        (index) => index == total - 2 ? 1 : null,
      );
    }
    final pattern =
        SimulatedDailyRecordTrendRepository._weekPatterns[kind] ??
        const <double?>[1, null, 1, 1, null, 1, 1];
    return List<double?>.generate(total, (index) => pattern[index % 7]);
  }

  List<RecordDailyPoint> pointsFor(List<double?> values) => <RecordDailyPoint>[
    for (var index = 0; index < values.length; index += 1)
      RecordDailyPoint(
        date: DateTime(start.year, start.month, start.day + index),
        recorded: values[index] != null,
        value: values[index],
      ),
  ];

  RecordTrendAggregate aggregateFor(
    DailyRecordKind kind,
    List<double?> values,
  ) {
    final points = pointsFor(values);
    final valued = values.whereType<double>().toList(growable: false);
    final mean = valued.isEmpty
        ? null
        : valued.reduce((a, b) => a + b) / valued.length;
    final previousMean = mean == null
        ? null
        : kind == DailyRecordKind.water
        ? mean - 120
        : kind == DailyRecordKind.sleep
        ? mean - 0.2
        : mean;
    return RecordTrendAggregate(
      kind: kind,
      points: points,
      recordedDays: points.where((point) => point.recorded).length,
      mean: mean,
      previousMean: previousMean,
      delta: mean != null && previousMean != null ? mean - previousMean : null,
    );
  }

  return RecordTrendReport(
    period: period,
    windowStart: start,
    windowEnd: end,
    previousWindowStart: previousStart,
    previousWindowEnd: previousEnd,
    aggregates: <RecordTrendAggregate>[
      for (final kind in SimulatedDailyRecordTrendRepository._order)
        aggregateFor(kind, valuesFor(kind)),
    ],
  );
}

// Named aliases keep the const summary list above readable.
const DailyRecordItem _records0 = DailyRecordItem(
  id: 'dr_2026_06_18',
  kind: DailyRecordKind.meal,
  occurredAt: '2026-06-18T07:40:00+08:00',
  occurredTime: '07:40',
  title: '早餐',
  value: '燕麦牛奶配水煮蛋',
  unit: '份',
  source: 'manual',
  createdAt: SimulatedDailyRecordRepository._createdAt,
  updatedAt: SimulatedDailyRecordRepository._createdAt,
);

/// Multi-day imported-component fixture: two weigh-ins a week apart and seven
/// consecutive sleep windows ending on [selectedDate]. Dates move with the
/// selected day so the screenshot's "last night" is always the anchor day.
List<DailyRecordItem> simulatedImportedRecentRecords(DateTime selectedDate) {
  const createdAt = SimulatedDailyRecordRepository._createdAt;
  final day = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
  String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  final records = <DailyRecordItem>[];
  for (final (offset, weight) in const [(7, 70.5), (0, 69.8)]) {
    final date = DateTime(day.year, day.month, day.day - offset);
    final text = weight.toStringAsFixed(1);
    records.add(
      DailyRecordItem(
        id: 'sim_weight_$offset',
        kind: DailyRecordKind.vital,
        occurredAt: dateKey(date),
        occurredTime: '07:30',
        value: text,
        unit: 'kg',
        source: 'health_platform',
        payload: <String, dynamic>{
          'vitalType': 'weight',
          'value': weight,
          'unit': 'kg',
        },
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
    );
  }

  const sleepMinutes = <int>[450, 405, 420, 390, 480, 435, 410];
  for (var offset = 0; offset < sleepMinutes.length; offset += 1) {
    final wake = DateTime(day.year, day.month, day.day - offset, 6, 30);
    final bed = wake.subtract(Duration(minutes: sleepMinutes[offset]));
    records.add(
      DailyRecordItem(
        id: 'sim_sleep_$offset',
        kind: DailyRecordKind.sleep,
        occurredAt: dateKey(wake),
        occurredTime: '06:30',
        source: offset == 0 ? 'health_platform' : 'simulated',
        payload: <String, dynamic>{
          'startedAt': bed.toIso8601String(),
          'endedAt': wake.toIso8601String(),
          'durationMinutes': sleepMinutes[offset],
          'sleepType': 'nightSleep',
          'quality': 'good',
        },
        createdAt: createdAt,
        updatedAt: createdAt,
      ),
    );
  }
  return records;
}

const DailyRecordItem _records1 = DailyRecordItem(
  id: 'dr_2026_06_18_bp',
  kind: DailyRecordKind.vital,
  occurredAt: '2026-06-18T08:05:00+08:00',
  occurredTime: '08:05',
  title: '晨起血压',
  value: '118/76',
  unit: 'mmHg',
  source: 'manual',
  createdAt: SimulatedDailyRecordRepository._createdAt,
  updatedAt: SimulatedDailyRecordRepository._createdAt,
);

// ---------------------------------------------------------------------------
// Review dashboard
// ---------------------------------------------------------------------------

/// Simulated [ReviewDashboardRepository] backing the Review tab capture.
class SimulatedReviewDashboardRepository implements ReviewDashboardRepository {
  const SimulatedReviewDashboardRepository();

  @override
  TaskEither<LucentFailure, ReviewDashboard> fetchDashboard(
    ReviewDashboardQuery query,
  ) => TaskEither.right(_dashboardFor(query));

  @override
  TaskEither<LucentFailure, ReviewInsightFeedback> submitInsightFeedback({
    required ReviewInsightTargetType targetType,
    required String targetId,
    required ReviewInsightFeedback feedback,
  }) => TaskEither.right(feedback);

  @override
  Future<ReviewDashboard> get signedOutDashboard => Future.value(
    _dashboardFor(
      const ReviewDashboardQuery(range: ReviewDashboardRange.last7Days),
    ),
  );

  static ReviewDashboard _dashboardFor(ReviewDashboardQuery query) {
    final startDate =
        query.startDate ?? clock.now().subtract(const Duration(days: 7));
    final endDate = query.endDate ?? clock.now();
    return _dashboard.copyWith(
      range: query.range,
      startDate: _dateOnly(startDate),
      endDate: _dateOnly(endDate),
    );
  }

  static String _dateOnly(DateTime date) {
    final local = date.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static ReviewObservedMetric _metric({
    required double value,
    required int observedCount,
    required int expectedCount,
  }) => ReviewObservedMetric(
    value: value,
    state: ReviewObservedMetricState.observed,
    coverage: ReviewObservedMetricCoverage.sufficient,
    sources: const <ReviewObservedMetricSource>[
      ReviewObservedMetricSource.manual,
      ReviewObservedMetricSource.derived,
    ],
    observedCount: observedCount,
    expectedCount: expectedCount,
    windowStart: '2026-06-12',
    windowEnd: '2026-06-18',
  );

  static const _adherenceSparkline = <double>[74, 78, 80, 79, 84, 81, 82];

  static const _weekPresence = <ReviewTrendPresence>[
    ReviewTrendPresence(date: '2026-06-12', recorded: true),
    ReviewTrendPresence(date: '2026-06-13', recorded: true),
    ReviewTrendPresence(date: '2026-06-14', recorded: true),
    ReviewTrendPresence(date: '2026-06-15', recorded: true),
    ReviewTrendPresence(date: '2026-06-16', recorded: true),
    ReviewTrendPresence(date: '2026-06-17', recorded: true),
    ReviewTrendPresence(date: '2026-06-18', recorded: true),
  ];

  static final _dashboard = ReviewDashboard(
    range: ReviewDashboardRange.last7Days,
    startDate: _dateOnly(clock.now().subtract(const Duration(days: 7))),
    endDate: _dateOnly(clock.now()),
    generatedAt: clock.now().toIso8601String(),
    metrics: <ReviewMetric>[
      ReviewMetric(
        kind: ReviewDataKind.medication,
        iconName: 'tablets',
        color: SemanticColor.primary,
        value: '82',
        unit: '%',
        status: ReviewStatus.good,
        delta: '+4%',
        direction: ReviewMetricDirection.up,
        sparkline: _adherenceSparkline,
        observedMetric: _metric(
          value: 82,
          observedCount: 23,
          expectedCount: 28,
        ),
      ),
      ReviewMetric(
        kind: ReviewDataKind.water,
        iconName: 'droplets',
        color: SemanticColor.info,
        value: '1500',
        unit: 'ml',
        status: ReviewStatus.stable,
        delta: '+120 ml',
        direction: ReviewMetricDirection.up,
        sparkline: const <double>[1200, 1400, 1650, 1500, 1750, 1600, 1500],
        observedMetric: _metric(
          value: 1500,
          observedCount: 6,
          expectedCount: 8,
        ),
      ),
      ReviewMetric(
        kind: ReviewDataKind.sleep,
        iconName: 'moon-star',
        color: SemanticColor.neutral,
        value: '7.2',
        unit: 'h',
        status: ReviewStatus.good,
        delta: '-0.3 h',
        direction: ReviewMetricDirection.down,
        sparkline: const <double>[6.8, 7.1, 7.4, 7.0, 7.6, 7.3, 7.2],
        observedMetric: _metric(value: 7.2, observedCount: 7, expectedCount: 7),
      ),
      ReviewMetric(
        kind: ReviewDataKind.general,
        iconName: 'heart-pulse',
        color: SemanticColor.success,
        value: '118/76',
        unit: 'mmHg',
        status: ReviewStatus.good,
        delta: '持平',
        direction: ReviewMetricDirection.flat,
        sparkline: const <double>[120, 119, 121, 117, 118, 119, 118],
        observedMetric: _metric(value: 118, observedCount: 7, expectedCount: 7),
      ),
    ],
    trends: <ReviewTrendSeries>[
      ReviewTrendSeries(
        kind: ReviewDataKind.medication,
        color: SemanticColor.primary,
        unit: '%',
        values: _adherenceSparkline,
        presence: _weekPresence,
        currentValue: '82',
        observedMetric: _metric(
          value: 82,
          observedCount: 23,
          expectedCount: 28,
        ),
      ),
      ReviewTrendSeries(
        kind: ReviewDataKind.water,
        color: SemanticColor.info,
        unit: 'ml',
        values: const <double>[1200, 1400, 1650, 1500, 1750, 1600, 1500],
        presence: _weekPresence,
        currentValue: '1500',
        observedMetric: _metric(
          value: 1500,
          observedCount: 6,
          expectedCount: 8,
        ),
      ),
      ReviewTrendSeries(
        kind: ReviewDataKind.sleep,
        color: SemanticColor.neutral,
        unit: 'h',
        values: const <double>[6.8, 7.1, 7.4, 7.0, 7.6, 7.3, 7.2],
        presence: _weekPresence,
        currentValue: '7.2',
        observedMetric: _metric(value: 7.2, observedCount: 7, expectedCount: 7),
      ),
    ],
    findings: const <ReviewFinding>[
      ReviewFinding(
        id: 'medication_stable',
        kind: ReviewInsightKind.medication,
        iconName: 'badge-check',
        color: SemanticColor.primary,
        title: '服药依从率 82%',
        body: '本周 28 次计划服药完成 23 次，晚间那一次最容易漏服。',
        evidence: [
          ReviewEvidenceRef(
            kind: ReviewDataKind.medication,
            date: '2026-06-18',
          ),
        ],
      ),
      ReviewFinding(
        id: 'hydration_low',
        kind: ReviewInsightKind.hydration,
        iconName: 'droplets',
        color: SemanticColor.info,
        title: '饮水集中在上午',
        body: '1500 ml 中有 1000 ml 在 12:00 前完成，午后偏少。',
        evidence: [
          ReviewEvidenceRef(kind: ReviewDataKind.water, date: '2026-06-18'),
        ],
      ),
      ReviewFinding(
        id: 'sleep_insufficient',
        kind: ReviewInsightKind.sleep,
        iconName: 'moon-star',
        color: SemanticColor.neutral,
        title: '入睡时间稳定',
        body: '最近 7 天平均入睡 23:10，睡眠时长在 6.8 至 7.6 小时之间。',
        evidence: [
          ReviewEvidenceRef(kind: ReviewDataKind.sleep, date: '2026-06-18'),
        ],
      ),
    ],
    exportActions: const <ReviewExportAction>[
      ReviewExportAction(
        kind: ReviewExportKind.hospital,
        iconName: 'briefcase-medical',
        color: SemanticColor.primary,
      ),
      ReviewExportAction(
        kind: ReviewExportKind.monthly,
        iconName: 'bar-chart',
        color: SemanticColor.primary,
      ),
      ReviewExportAction(
        kind: ReviewExportKind.print,
        iconName: 'arrow-down-to-line',
        color: SemanticColor.primary,
      ),
      ReviewExportAction(
        kind: ReviewExportKind.clinicShare,
        iconName: 'share-2',
        color: SemanticColor.primary,
      ),
    ],
    patterns: const <ReviewPatternCard>[
      ReviewPatternCard(
        id: 'evening_misses',
        kind: ReviewInsightKind.medication,
        iconName: 'badge-check',
        color: SemanticColor.primary,
        title: '晚间漏服偏多',
        status: ReviewStatus.needsAttention,
        body: '近 7 天有 5 次 20:00 的药未记录，白天几乎不缺席。',
        sparkline: _adherenceSparkline,
        evidence: [
          ReviewEvidenceRef(
            kind: ReviewDataKind.medication,
            date: '2026-06-18',
          ),
        ],
      ),
      ReviewPatternCard(
        id: 'afternoon_hydration_low',
        kind: ReviewInsightKind.hydration,
        iconName: 'droplets',
        color: SemanticColor.info,
        title: '午后饮水偏低',
        status: ReviewStatus.stable,
        body: '14:00 至 18:00 的平均饮水为 210 ml。',
        sparkline: <double>[420, 380, 260, 240, 210, 230, 210],
        evidence: [
          ReviewEvidenceRef(kind: ReviewDataKind.water, date: '2026-06-18'),
        ],
      ),
      ReviewPatternCard(
        id: 'weekend_sleep_better',
        kind: ReviewInsightKind.sleep,
        iconName: 'moon-star',
        color: SemanticColor.neutral,
        title: '周末睡得更好',
        status: ReviewStatus.good,
        body: '周末平均 7.5 小时，工作日平均 7.0 小时。',
        sparkline: <double>[6.9, 7.0, 7.1, 7.0, 7.2, 7.5, 7.6],
        evidence: [
          ReviewEvidenceRef(kind: ReviewDataKind.sleep, date: '2026-06-18'),
        ],
      ),
      ReviewPatternCard(
        id: 'stable_blood_pressure',
        kind: ReviewInsightKind.general,
        iconName: 'trending-up',
        color: SemanticColor.success,
        title: '血压保持平稳',
        status: ReviewStatus.good,
        body: '晨起血压 7 天都在 117–121 / 74–78 mmHg 区间。',
        sparkline: <double>[120, 119, 121, 117, 118, 119, 118],
        evidence: [
          ReviewEvidenceRef(kind: ReviewDataKind.general, date: '2026-06-18'),
        ],
      ),
    ],
    digestEnabled: true,
  );
}

/// Simulated GPS trail for the activity record fixture.
TrailResponse simulatedTrailFor(String recordId) {
  final points = <TrailResponsePoints>[
    TrailResponsePoints(
      lat: 31.2304,
      lng: 121.4737,
      timestamp: '2026-06-18T10:00:00.000Z',
      altitudeM: 8.5,
      speedMps: 2.6,
    ),
    TrailResponsePoints(
      lat: 31.2312,
      lng: 121.4751,
      timestamp: '2026-06-18T10:05:00.000Z',
      altitudeM: 8.8,
      speedMps: 2.8,
    ),
    TrailResponsePoints(
      lat: 31.2328,
      lng: 121.4772,
      timestamp: '2026-06-18T10:10:00.000Z',
      altitudeM: 9.1,
      speedMps: 3.0,
    ),
    TrailResponsePoints(
      lat: 31.2344,
      lng: 121.4760,
      timestamp: '2026-06-18T10:15:00.000Z',
      altitudeM: 9.4,
      speedMps: 2.9,
    ),
    TrailResponsePoints(
      lat: 31.2360,
      lng: 121.4781,
      timestamp: '2026-06-18T10:20:00.000Z',
      altitudeM: 9.0,
      speedMps: 2.7,
    ),
    TrailResponsePoints(
      lat: 31.2375,
      lng: 121.4802,
      timestamp: '2026-06-18T10:25:00.000Z',
      altitudeM: 8.6,
      speedMps: 2.5,
    ),
  ];
  return TrailResponse(
    recordId: recordId,
    points: points,
    pointCount: points.length,
    startedAt: '2026-06-18T10:00:00.000Z',
    endedAt: '2026-06-18T10:25:00.000Z',
    createdAt: '2026-06-18T10:30:00.000Z',
    updatedAt: '2026-06-18T10:30:00.000Z',
  );
}
