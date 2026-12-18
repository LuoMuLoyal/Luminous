import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:luminous/shared/domain/semantic.dart';

part 'dashboard.freezed.dart';

@freezed
abstract class RecordDashboard with _$RecordDashboard {
  const factory RecordDashboard({
    required DateTime selectedDate,
    required int selectedDay,
    required List<RecordCalendarDay> monthDays,
    required List<RecordQuickAction> quickActions,
    required RecordDaySummary summary,
    required List<RecordFilter> filters,
    required List<RecordTimelineEntry> timeline,
    required List<RecordTrend> trends,
  }) = _RecordDashboard;

  /// A minimal dashboard for signed-out users with no real or mock data.
  /// Includes standard quick-actions and filters (UI structure only).
  static RecordDashboard signedOut(DateTime selectedDate) {
    return RecordDashboard(
      selectedDate: selectedDate,
      selectedDay: selectedDate.day,
      monthDays: const <RecordCalendarDay>[],
      quickActions: defaultQuickActions,
      summary: const RecordDaySummary(items: <RecordSummaryItem>[]),
      filters: _defaultFilters,
      timeline: const <RecordTimelineEntry>[],
      trends: const <RecordTrend>[],
    );
  }

  static final List<RecordQuickAction> defaultQuickActions =
      <RecordQuickAction>[
        const RecordQuickAction(
          type: RecordEntryType.symptom,
          iconName: 'thermometer',
          titleKey: RecordCopyKey.typeSymptom,
          subtitleKey: RecordCopyKey.summaryRecorded,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.medication,
          iconName: 'tablets',
          titleKey: RecordCopyKey.typeMedication,
          subtitleKey: RecordCopyKey.summaryRecorded,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.water,
          iconName: 'droplets',
          titleKey: RecordCopyKey.typeWater,
          subtitleKey: RecordCopyKey.summaryCupsUnit,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.meal,
          iconName: 'utensils',
          titleKey: RecordCopyKey.typeMeal,
          subtitleKey: RecordCopyKey.summaryTimesUnit,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.sleep,
          iconName: 'moon-star',
          titleKey: RecordCopyKey.typeSleep,
          subtitleKey: RecordCopyKey.summaryRecorded,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.mood,
          iconName: 'smile',
          titleKey: RecordCopyKey.typeMood,
          subtitleKey: RecordCopyKey.summaryRecorded,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
        const RecordQuickAction(
          type: RecordEntryType.note,
          iconName: 'file-text',
          titleKey: RecordCopyKey.typeNote,
          subtitleKey: RecordCopyKey.summaryRecorded,
          accent: SemanticColor.primary,
          softColor: SemanticColor.neutral,
        ),
      ];

  /// Returns the built-in quick action for [type], or null when the type has
  /// no quick action (e.g. vitals / activity).
  static RecordQuickAction? quickActionFor(RecordEntryType type) {
    for (final action in defaultQuickActions) {
      if (action.type == type) return action;
    }
    return null;
  }

  static final _defaultFilters = <RecordFilter>[
    const RecordFilter(
      type: RecordEntryType.symptom,
      titleKey: RecordCopyKey.typeSymptom,
      iconName: 'briefcase-medical',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.medication,
      titleKey: RecordCopyKey.typeMedication,
      iconName: 'tablets',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.water,
      titleKey: RecordCopyKey.typeWater,
      iconName: 'droplets',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.meal,
      titleKey: RecordCopyKey.typeMeal,
      iconName: 'utensils',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.sleep,
      titleKey: RecordCopyKey.typeSleep,
      iconName: 'moon-star',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.mood,
      titleKey: RecordCopyKey.typeMood,
      iconName: 'smile',
      accent: SemanticColor.primary,
      selected: false,
    ),
    const RecordFilter(
      type: RecordEntryType.note,
      titleKey: RecordCopyKey.typeNote,
      iconName: 'file-text',
      accent: SemanticColor.primary,
      selected: false,
    ),
  ];
}

@freezed
abstract class RecordCalendarDay with _$RecordCalendarDay {
  const factory RecordCalendarDay({
    required int day,
    required bool inMonth,
    required bool selected,
    required List<SemanticColor> markers,
    @Default(false) bool hasAlert,
  }) = _RecordCalendarDay;
}

@freezed
abstract class RecordQuickAction with _$RecordQuickAction {
  const factory RecordQuickAction({
    required RecordEntryType type,
    required String iconName,
    required RecordCopyKey titleKey,
    required RecordCopyKey subtitleKey,
    required SemanticColor accent,
    required SemanticColor softColor,
    @Default(false) bool locked,
  }) = _RecordQuickAction;
}

@freezed
abstract class RecordDaySummary with _$RecordDaySummary {
  const factory RecordDaySummary({required List<RecordSummaryItem> items}) =
      _RecordDaySummary;
}

@freezed
abstract class RecordSummaryItem with _$RecordSummaryItem {
  const factory RecordSummaryItem({
    required RecordEntryType type,
    required String iconName,
    required RecordCopyKey titleKey,
    required String value,
    RecordCopyKey? unitKey,
    RecordCopyKey? detailKey,
    required SemanticColor accent,
    required SemanticColor softColor,
  }) = _RecordSummaryItem;
}

@freezed
abstract class RecordFilter with _$RecordFilter {
  const factory RecordFilter({
    required RecordEntryType type,
    required RecordCopyKey titleKey,
    required String iconName,
    required SemanticColor accent,
    required bool selected,
    @Default(false) bool locked,
  }) = _RecordFilter;
}

@freezed
abstract class RecordTimelineEntry with _$RecordTimelineEntry {
  const factory RecordTimelineEntry({
    required String time,
    required RecordEntryType type,
    required String iconName,
    required SemanticColor accent,
    required SemanticColor softColor,
    required RecordCopyKey titleKey,
    String? value,
    RecordCopyKey? valueKey,
    RecordCopyKey? unitKey,
    RecordCopyKey? detailKey,
    String? rawDetail,
    RecordCopyKey? badgeKey,
    RecordCopyKey? imagePlaceholderKey,
    String? imageUrl,
    String? trailingIconName,

    /// 餐食条目的粗化热量区间(只有数字与连接符,例如 `500–800`),由视图层
    /// 套上本地化文案后显示在右侧角标位;没有可用的区间时为 null。
    String? mealCalorieLabel,

    /// When non-null, the view should use this raw string instead of resolving
    /// [titleKey] through [recordCopy].
    String? rawTitle,

    /// When non-null, this timeline entry represents a real daily record
    /// that can be edited or deleted via the daily-record API.
    String? recordId,
  }) = _RecordTimelineEntry;
}

@freezed
abstract class RecordTrend with _$RecordTrend {
  const factory RecordTrend({
    required RecordTrendKind kind,
    required RecordCopyKey titleKey,
    required RecordCopyKey rangeKey,
    required SemanticColor color,
    required List<double> points,
    SemanticColor? secondaryColor,
    @Default([]) List<double> secondaryPoints,
    @Default([]) List<double> bars,
    RecordCopyKey? legendKey,
    RecordCopyKey? secondaryLegendKey,
  }) = _RecordTrend;
}

enum RecordEntryType {
  meal,
  vitals,
  water,
  mood,
  symptom,
  activity,
  medication,
  sleep,
  heartRate,
  weight,
  note,
}

enum RecordTrendKind { bloodSugar, hydration }

enum RecordCopyKey {
  weekdaySun,
  weekdayMon,
  weekdayTue,
  weekdayWed,
  weekdayThu,
  weekdayFri,
  weekdaySat,
  typeMeal,
  typeVitals,
  typeWater,
  typeMood,
  typeSymptom,
  typeActivity,
  typeMedication,
  typeSleep,
  typeHeartRate,
  typeWeight,
  typeNote,
  summaryMealTitle,
  summaryWaterTitle,
  summaryLatestVitalTitle,
  summaryMoodTitle,
  summaryTimesUnit,
  summaryCupsUnit,
  summaryMlUnit,
  summaryRecorded,
  summaryNormal,
  timelineMealLunch,
  timelineMealName,
  timelineMealNutrition,
  timelineMealAnalyzingBadge,
  timelineMealFailedBadge,
  timelineAiBadge,
  timelineBloodPressure,
  timelineBloodPressureDetail,
  timelineManualBadge,
  timelineWaterAmount,
  timelineWaterProgress,
  timelineMedicationName,
  timelineMedicationDetail,
  timelineMoodCalm,
  timelineMoodDetail,
  timelineMoodGreat,
  timelineMoodGood,
  timelineMoodOkay,
  timelineMoodBad,
  timelineMoodTerrible,
  timelineSymptomRecord,
  timelineSymptomDetail,
  timelineSleepRecord,
  timelineSleepDetail,
  timelineHeartRateDetail,
  timelineWeightDetail,
  trendBloodSugarTitle,
  trendBloodSugarLegend,
  trendHydrationTitle,
  range7Days,
  range30Days,
  foodImagePlaceholder,
  metricHeartRate,
  metricBloodPressure,
  metricBloodOxygen,
  metricBloodGlucose,
  metricBodyTemperature,
  metricWeight,
  metricRespiratoryRate,
  metricSteps,
  metricFlightsClimbed,
  metricExerciseTime,
  metricHeight,
  metricWater,
}
