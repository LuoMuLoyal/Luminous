import 'package:luminous/features/health_context/domain/services/unit_conversion.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/presentation/providers/labels/copy.dart';
import 'package:luminous/l10n/app_localizations.dart';

/// Orders same-day records by occurrence date/time (ascending).
int compareRecords(DailyRecordItem a, DailyRecordItem b) {
  final byDate = a.occurredAt.compareTo(b.occurredAt);
  if (byDate != 0) return byDate;
  return (a.occurredTime ?? '').compareTo(b.occurredTime ?? '');
}

/// Returns the localized mood label for a mood record, or null when the
/// record is not a mood or has no recognizable mood payload.
String? moodLabel(AppLocalizations l10n, DailyRecordItem record) {
  if (record.kind != DailyRecordKind.mood) return null;
  final label = record.payload?['moodLabel'];
  if (label is! String) return null;
  return switch (label) {
    'great' => l10n.recordTimelineMoodGreat,
    'good' => l10n.recordTimelineMoodGood,
    'okay' => l10n.recordTimelineMoodOkay,
    'bad' => l10n.recordTimelineMoodBad,
    'terrible' => l10n.recordTimelineMoodTerrible,
    _ => null,
  };
}

/// Resolves the localized metric name for a health-sync record from its
/// payload's stable metric keys (`vitalType`, `activityType`, `metricType`).
///
/// Returns null for non-metric records (manual entries, meals, moods, etc.)
/// or payloads without a recognized metric key. Legacy records whose title
/// was persisted as Chinese copy are still recognized here because the
/// payload keys are independent of the stored title.
RecordCopyKey? metricTitleKeyFor(DailyRecordItem record) {
  final payload = record.payload;
  if (payload == null) return null;

  final vitalType = payload['vitalType'];
  if (vitalType is String) {
    return switch (vitalType) {
      'heartRate' => RecordCopyKey.metricHeartRate,
      'bloodPressure' => RecordCopyKey.metricBloodPressure,
      'bloodOxygen' => RecordCopyKey.metricBloodOxygen,
      'bloodGlucose' => RecordCopyKey.metricBloodGlucose,
      'bodyTemperature' => RecordCopyKey.metricBodyTemperature,
      'weight' => RecordCopyKey.metricWeight,
      'respiratoryRate' => RecordCopyKey.metricRespiratoryRate,
      'height' => RecordCopyKey.metricHeight,
      _ => null,
    };
  }

  final activityType = payload['activityType'];
  if (activityType is String) {
    return switch (activityType) {
      'steps' => RecordCopyKey.metricSteps,
      'flightsClimbed' => RecordCopyKey.metricFlightsClimbed,
      'exerciseTime' => RecordCopyKey.metricExerciseTime,
      _ => null,
    };
  }

  if (payload['metricType'] == 'water') return RecordCopyKey.metricWater;
  return null;
}

/// Returns the localized metric name for a health-sync record, or null when
/// [record] is not a recognizable metric record.
String? metricTitle(AppLocalizations l10n, DailyRecordItem record) {
  final key = metricTitleKeyFor(record);
  return key == null ? null : recordCopy(l10n, key);
}

/// Resolves the display title for a record detail view: localized metric name
/// for health-sync metrics (including legacy rows with persisted Chinese
/// titles), otherwise the record's own title, falling back to the kind label.
String recordDisplayTitle(AppLocalizations l10n, DailyRecordItem record) {
  return metricTitle(l10n, record) ??
      nonEmpty(record.title) ??
      kindLabel(l10n, record.kind);
}

/// Returns the raw title to seed the edit form with. Metric records keep the
/// title empty because their display name is derived from payload keys at
/// render time; seeding the legacy Chinese title would let it be saved back.
String editableRecordTitle(DailyRecordItem record) {
  if (metricTitleKeyFor(record) != null) return '';
  return record.title ?? '';
}

String kindLabel(AppLocalizations l10n, DailyRecordKind kind) {
  return switch (kind) {
    DailyRecordKind.water => l10n.recordTypeWater,
    DailyRecordKind.meal => l10n.recordTypeMeal,
    DailyRecordKind.vital => l10n.recordTypeVitals,
    DailyRecordKind.mood => l10n.recordTypeMood,
    DailyRecordKind.symptom => l10n.recordTypeSymptom,
    DailyRecordKind.activity => l10n.recordTypeActivity,
    DailyRecordKind.note => l10n.recordCreateKindNote,
    DailyRecordKind.sleep => l10n.recordTypeSleep,
  };
}

String valueWithUnit(String value, String? unit) {
  final trimmedUnit = unit?.trim();
  if (trimmedUnit == null || trimmedUnit.isEmpty) return value;
  return '$value $trimmedUnit';
}

/// Formats an ml value as a fl oz string with one decimal place for the
/// imperial water progress label (e.g. "18.6"). Display-only conversion;
/// storage stays in ml.
String formatFlOz(num ml) => waterInFlOz(ml).toStringAsFixed(1);

String? nonEmpty(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

String sleepQualityLabel(AppLocalizations l10n, String quality) {
  return switch (quality) {
    'poor' => l10n.recordSleepQualityPoor,
    'fair' => l10n.recordSleepQualityFair,
    'good' => l10n.recordSleepQualityGood,
    'excellent' => l10n.recordSleepQualityExcellent,
    _ => quality,
  };
}

/// Maps a record source wire value to a user-facing label.
/// Returns the raw value for unknown sources so data is not hidden.
String sourceLabel(AppLocalizations l10n, String source) {
  return switch (source) {
    'manual' => l10n.recordSourceManual,
    'local' => l10n.recordSourceLocal,
    'ai' => l10n.recordSourceAi,
    'import' => l10n.recordSourceImport,
    _ => source,
  };
}
