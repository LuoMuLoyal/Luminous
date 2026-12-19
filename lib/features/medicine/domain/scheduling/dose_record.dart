// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.
//
// Adapted for Luminous: profile scoping is left to the caller; only the
// adherence-relevant fields are kept.

import 'scheduled_dose.dart';

/// The user's action on a scheduled dose.
enum DoseOutcome { taken, skipped }

/// A recorded outcome for one dose occurrence.
final class DoseRecord {
  const DoseRecord({
    required this.id,
    required this.medicationId,
    required this.scheduledTime,
    required this.outcome,
    required this.recordedAt,
  });

  final String id;
  final String medicationId;

  /// For scheduled doses this matches the generated occurrence; for as-needed
  /// doses it is the moment the dose was logged.
  final DateTime scheduledTime;
  final DoseOutcome outcome;

  /// Actual timestamp of the user's action.
  final DateTime recordedAt;

  /// Matches this record to its [ScheduledDose].
  String get doseKey => ScheduledDose.doseKey(medicationId, scheduledTime);
}
