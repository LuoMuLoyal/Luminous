import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/quick_entry_preferences.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:luminous/features/record/presentation/utils/fast_entry_choices.dart';
import 'package:luminous/l10n/app_localizations.dart';

String recordCopy(AppLocalizations l10n, RecordCopyKey key) {
  return switch (key) {
    RecordCopyKey.weekdaySun => l10n.recordWeekdaySun,
    RecordCopyKey.weekdayMon => l10n.recordWeekdayMon,
    RecordCopyKey.weekdayTue => l10n.recordWeekdayTue,
    RecordCopyKey.weekdayWed => l10n.recordWeekdayWed,
    RecordCopyKey.weekdayThu => l10n.recordWeekdayThu,
    RecordCopyKey.weekdayFri => l10n.recordWeekdayFri,
    RecordCopyKey.weekdaySat => l10n.recordWeekdaySat,
    RecordCopyKey.typeMeal => l10n.recordTypeMeal,
    RecordCopyKey.typeVitals => l10n.recordTypeVitals,
    RecordCopyKey.typeWater => l10n.recordTypeWater,
    RecordCopyKey.typeMood => l10n.recordTypeMood,
    RecordCopyKey.typeSymptom => l10n.recordTypeSymptom,
    RecordCopyKey.typeActivity => l10n.recordTypeActivity,
    RecordCopyKey.typeMedication => l10n.recordTypeMedication,
    RecordCopyKey.typeSleep => l10n.recordTypeSleep,
    RecordCopyKey.typeHeartRate => l10n.recordTypeHeartRate,
    RecordCopyKey.typeWeight => l10n.recordTypeWeight,
    RecordCopyKey.typeNote => l10n.recordCreateKindNote,
    RecordCopyKey.summaryMealTitle => l10n.recordSummaryMealTitle,
    RecordCopyKey.summaryWaterTitle => l10n.recordSummaryWaterTitle,
    RecordCopyKey.summaryLatestVitalTitle => l10n.recordSummaryLatestVitalTitle,
    RecordCopyKey.summaryMoodTitle => l10n.recordSummaryMoodTitle,
    RecordCopyKey.summaryTimesUnit => l10n.recordSummaryTimesUnit,
    RecordCopyKey.summaryCupsUnit => l10n.recordSummaryCupsUnit,
    RecordCopyKey.summaryMlUnit => l10n.recordSummaryMlUnit,
    RecordCopyKey.summaryRecorded => l10n.recordSummaryRecorded,
    RecordCopyKey.summaryNormal => l10n.recordSummaryNormal,
    RecordCopyKey.timelineMealLunch => l10n.recordTimelineMealLunch,
    RecordCopyKey.timelineMealName => l10n.recordTimelineMealName,
    RecordCopyKey.timelineMealNutrition => l10n.recordTimelineMealNutrition,
    RecordCopyKey.timelineMealAnalyzingBadge =>
      l10n.recordMealAnalysisStatusAnalyzing,
    RecordCopyKey.timelineMealFailedBadge =>
      l10n.recordMealAnalysisStatusFailed,
    RecordCopyKey.timelineAiBadge => l10n.recordTimelineAiBadge,
    RecordCopyKey.timelineBloodPressure => l10n.recordTimelineBloodPressure,
    RecordCopyKey.timelineBloodPressureDetail =>
      l10n.recordTimelineBloodPressureDetail,
    RecordCopyKey.timelineManualBadge => l10n.recordTimelineManualBadge,
    RecordCopyKey.timelineWaterAmount => l10n.recordTimelineWaterAmount,
    RecordCopyKey.timelineWaterProgress => l10n.recordTimelineWaterProgress,
    RecordCopyKey.timelineMedicationName => l10n.recordTimelineMedicationName,
    RecordCopyKey.timelineMedicationDetail =>
      l10n.recordTimelineMedicationDetail,
    RecordCopyKey.timelineMoodCalm => l10n.recordTimelineMoodCalm,
    RecordCopyKey.timelineMoodDetail => l10n.recordTimelineMoodDetail,
    RecordCopyKey.timelineMoodGreat => l10n.recordTimelineMoodGreat,
    RecordCopyKey.timelineMoodGood => l10n.recordTimelineMoodGood,
    RecordCopyKey.timelineMoodOkay => l10n.recordTimelineMoodOkay,
    RecordCopyKey.timelineMoodBad => l10n.recordTimelineMoodBad,
    RecordCopyKey.timelineMoodTerrible => l10n.recordTimelineMoodTerrible,
    RecordCopyKey.timelineSymptomRecord => l10n.recordTimelineSymptomRecord,
    RecordCopyKey.timelineSymptomDetail => l10n.recordTimelineSymptomDetail,
    RecordCopyKey.timelineSleepRecord => l10n.recordTimelineSleepRecord,
    RecordCopyKey.timelineSleepDetail => l10n.recordTimelineSleepDetail,
    RecordCopyKey.timelineHeartRateDetail => l10n.recordTimelineHeartRateDetail,
    RecordCopyKey.timelineWeightDetail => l10n.recordTimelineWeightDetail,
    RecordCopyKey.trendBloodSugarTitle => l10n.recordTrendBloodSugarTitle,
    RecordCopyKey.trendBloodSugarLegend => l10n.recordTrendBloodSugarLegend,
    RecordCopyKey.trendHydrationTitle => l10n.recordTrendHydrationTitle,
    RecordCopyKey.range7Days => l10n.recordRange7Days,
    RecordCopyKey.range30Days => l10n.recordRange30Days,
    RecordCopyKey.foodImagePlaceholder => l10n.recordFoodImagePlaceholder,
    RecordCopyKey.metricHeartRate => l10n.healthSyncMetricHeartRate,
    RecordCopyKey.metricBloodPressure => l10n.healthSyncMetricBloodPressure,
    RecordCopyKey.metricBloodOxygen => l10n.healthSyncMetricBloodOxygen,
    RecordCopyKey.metricBloodGlucose => l10n.healthSyncMetricBloodGlucose,
    RecordCopyKey.metricBodyTemperature => l10n.healthSyncMetricBodyTemperature,
    RecordCopyKey.metricWeight => l10n.healthSyncMetricWeight,
    RecordCopyKey.metricRespiratoryRate => l10n.healthSyncMetricRespiratoryRate,
    RecordCopyKey.metricSteps => l10n.healthSyncMetricSteps,
    RecordCopyKey.metricFlightsClimbed => l10n.healthSyncMetricFlightsClimbed,
    RecordCopyKey.metricExerciseTime => l10n.healthSyncMetricExerciseTime,
    RecordCopyKey.metricHeight => l10n.healthSyncMetricHeight,
    RecordCopyKey.metricWater => l10n.healthSyncMetricWater,
  };
}

/// Localized label for a water quick-entry default choice.
String waterDefaultLabel(AppLocalizations l10n, QuickEntryWaterDefault option) {
  return switch (option) {
    QuickEntryWaterDefault.ml250 => l10n.recordFastChoiceWater250ml,
    QuickEntryWaterDefault.ml500 => l10n.recordFastChoiceWater500ml,
    QuickEntryWaterDefault.cup => l10n.recordFastChoiceWater1Cup,
    QuickEntryWaterDefault.times => l10n.recordFastChoiceWater1Time,
    QuickEntryWaterDefault.custom => l10n.recordQuickSettingsWaterCustom,
  };
}

/// Localized label for a water default option, showing the current custom
/// amount (e.g. `自定义 (300 ml)`) when [option] is the custom choice.
String waterDefaultOptionLabel(
  AppLocalizations l10n,
  QuickEntryWaterDefault option, {
  required int customMl,
}) {
  return option == QuickEntryWaterDefault.custom
      ? l10n.recordQuickSettingsWaterCustomValue(customMl)
      : waterDefaultLabel(l10n, option);
}

/// Localized label for a water quick-entry badge display mode.
String waterBadgeLabel(AppLocalizations l10n, QuickEntryWaterBadgeMode mode) {
  return switch (mode) {
    QuickEntryWaterBadgeMode.dailyTotal =>
      l10n.recordQuickSettingsWaterBadgeDailyTotal,
    QuickEntryWaterBadgeMode.dailyCount =>
      l10n.recordQuickSettingsWaterBadgeDailyCount,
    QuickEntryWaterBadgeMode.hidden => l10n.recordQuickSettingsWaterBadgeHidden,
  };
}

/// Localized label for a symptom severity code
/// (`mild` / `moderate` / `severe` / `unknown`).
String symptomSeverityLabel(AppLocalizations l10n, String severity) {
  return switch (severity) {
    'moderate' => l10n.recordFastChoiceSeverityModerate,
    'severe' => l10n.recordFastChoiceSeveritySevere,
    'unknown' => l10n.recordFastChoiceSeverityUnknown,
    _ => l10n.recordFastChoiceSeverityMild,
  };
}

/// Computes the updated set of enabled symptom choice **codes** after toggling
/// [choiceCode]. When the current set is empty (meaning all are enabled),
/// it starts from the full catalog.
List<String> toggleSymptomChoice({
  required List<String> currentChoices,
  required String choiceCode,
  required bool selected,
  required AppLocalizations l10n,
}) {
  final allCodes = recordFastEntryChoicesFor(
    DailyRecordKind.symptom,
    l10n,
  ).map(recordFastChoiceCode).whereType<String>();
  final current = Set<String>.from(
    currentChoices.isEmpty ? allCodes : currentChoices,
  );
  if (selected) {
    current.add(choiceCode);
  } else {
    current.remove(choiceCode);
  }
  return current.toList();
}

/// 时间线条目右侧角标的文案:优先 `badgeKey`,其次是餐食条目的粗化热量区间
/// (区间文案在这里套上本地化,数据层只提供数字)。没有角标内容时返回 null。
String? timelineBadgeLabel(AppLocalizations l10n, RecordTimelineEntry entry) {
  final badgeKey = entry.badgeKey;
  if (badgeKey != null) return recordCopy(l10n, badgeKey);

  final rangeLabel = entry.mealCalorieLabel;
  if (rangeLabel == null) return null;
  return l10n.recordMealCalorieRangeApprox(rangeLabel);
}
