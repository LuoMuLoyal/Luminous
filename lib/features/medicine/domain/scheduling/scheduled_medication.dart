// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.
//
// Adapted for Luminous: keeps only the schedule-relevant fields so existing
// medicine / reminder models can be mapped onto it without Drift or Flutter.

import 'schedule.dart';

/// The scheduling projection of a medication or reminder group.
final class ScheduledMedication {
  const ScheduledMedication({
    required this.id,
    required this.schedule,
    required this.startDate,
    this.endDate,
    this.archived = false,
  });

  final String id;
  final Schedule schedule;

  /// First active day (date component only is significant), inclusive.
  final DateTime startDate;

  /// Last active day (date component only is significant), inclusive.
  /// Null means open-ended.
  final DateTime? endDate;

  /// Archived items keep their history but stop producing scheduled doses.
  final bool archived;

  /// Whether [day] falls within the active date range (date granularity).
  bool isActiveOn(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (date.isBefore(start)) return false;
    final end = endDate;
    if (end != null) {
      final lastDay = DateTime(end.year, end.month, end.day);
      if (date.isAfter(lastDay)) return false;
    }
    return true;
  }
}
