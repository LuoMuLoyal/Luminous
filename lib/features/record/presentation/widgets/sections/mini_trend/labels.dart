import 'package:flutter/widgets.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/l10n/app_localizations.dart';

/// Localized label for one trend category.
String recordTrendKindLabel(AppLocalizations l10n, DailyRecordKind kind) {
  return switch (kind) {
    DailyRecordKind.symptom => l10n.recordTypeSymptom,
    DailyRecordKind.water => l10n.recordTypeWater,
    DailyRecordKind.meal => l10n.recordTypeMeal,
    DailyRecordKind.sleep => l10n.recordTypeSleep,
    DailyRecordKind.mood => l10n.recordTypeMood,
    DailyRecordKind.note => l10n.recordCreateKindNote,
    DailyRecordKind.vital => l10n.recordTypeVitals,
    DailyRecordKind.activity => l10n.recordTypeActivity,
  };
}

/// Semantic icon for one trend category.
IconData recordTrendKindIcon(DailyRecordKind kind) {
  return switch (kind) {
    DailyRecordKind.symptom => SemanticIcons.recordSymptom,
    DailyRecordKind.water => SemanticIcons.recordWater,
    DailyRecordKind.meal => SemanticIcons.recordMeal,
    DailyRecordKind.sleep => SemanticIcons.recordSleep,
    DailyRecordKind.mood => SemanticIcons.recordMood,
    DailyRecordKind.note => SemanticIcons.recordNote,
    DailyRecordKind.vital => SemanticIcons.recordVital,
    DailyRecordKind.activity => SemanticIcons.recordActivity,
  };
}

/// Formats a compact day count such as `1420 ml`, `7.5 h`, or `3 times`.
String recordTrendValueLabel(
  AppLocalizations l10n,
  DailyRecordKind kind,
  double value,
) {
  final formatted = formatTrendNumber(value);
  return switch (kind) {
    DailyRecordKind.water => '$formatted ${l10n.recordSummaryMlUnit}',
    DailyRecordKind.sleep => l10n.recordMiniTrendValueHours(formatted),
    _ => '$formatted ${l10n.recordSummaryTimesUnit}',
  };
}

/// Compact number formatting: whole values without decimals, otherwise 1 dp.
String formatTrendNumber(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

/// Axis tick label: numeric only; the metric unit is carried by the title and
/// mean so ticks stay narrow and readable on compact cards.
String recordTrendAxisLabel(double value) => formatTrendNumber(value);

/// Localized delta against the previous window.
String recordTrendDeltaLabel(
  AppLocalizations l10n,
  DailyRecordKind kind,
  double delta,
) {
  if (delta.abs() < 0.05) return l10n.recordMiniTrendDeltaFlat;
  final formatted = formatTrendNumber(delta.abs());
  final value = switch (kind) {
    DailyRecordKind.water => '$formatted ${l10n.recordSummaryMlUnit}',
    DailyRecordKind.sleep => l10n.recordMiniTrendValueHours(formatted),
    _ => '$formatted ${l10n.recordSummaryTimesUnit}',
  };
  return delta > 0
      ? l10n.recordMiniTrendDeltaUp(value)
      : l10n.recordMiniTrendDeltaDown(value);
}

/// Week / month range label used in chart semantics and category headers.
String recordTrendRangeLabel(AppLocalizations l10n, {required bool isWeek}) {
  return isWeek ? l10n.recordRange7Days : l10n.recordRange30Days;
}
