// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Sources: lib/domain/entities/dose.dart,
//          lib/domain/usecases/adherence_calculator.dart (models)
// Commit: 9e8c23d
// (https://github.com/DevMostafaHegazy/medication-tracker/commit/9e8c23d)
// Copyright (c) 2026 Mostafa Hegazy
//
// MIT License
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//
// Adapted for Luminous: pure models extracted from dose.dart and
// adherence_calculator.dart; no behavioural changes.
import '../taper/medication.dart';

/// Persisted outcome for a scheduled dose.
enum DoseStatus { taken, skipped }

/// Visual state used by Today and History.
enum DoseState { taken, skipped, late, upcoming, missed }

/// A concrete occurrence generated from a medication schedule.
class DoseSlot {
  const DoseSlot({
    required this.medication,
    required this.scheduledAt,
    required this.dose,
    required this.unit,
    required this.phaseIndex,
  });

  final Medication medication;
  final DateTime scheduledAt;
  final double dose;
  final String unit;
  final int phaseIndex;

  String get identityKey =>
      '${medication.id}:${scheduledAt.millisecondsSinceEpoch}';
}

/// A recorded action or decision for a scheduled dose.
class DoseLog {
  const DoseLog({
    this.id,
    required this.medicationId,
    required this.scheduledAt,
    required this.status,
    this.takenAt,
    required this.dose,
    required this.unit,
    this.phaseIndex,
    this.stockDecremented = false,
  });

  final int? id;
  final int medicationId;
  final DateTime scheduledAt;
  final DoseStatus status;
  final DateTime? takenAt;
  final double dose;
  final String unit;
  final int? phaseIndex;

  /// True only when this taken log actually decremented pill stock.
  final bool stockDecremented;

  bool get isTaken => status == DoseStatus.taken;
}

/// A generated dose joined with its optional record.
class DoseEntry {
  const DoseEntry({required this.slot, this.log, required this.now});

  final DoseSlot slot;
  final DoseLog? log;
  final DateTime now;

  bool get isHandled => log != null;

  DoseState get state {
    final logValue = log;
    if (logValue != null) {
      return logValue.status == DoseStatus.taken
          ? DoseState.taken
          : DoseState.skipped;
    }
    if (slot.scheduledAt.isAfter(now)) return DoseState.upcoming;
    if (LocalDate.isSameDay(slot.scheduledAt, now)) return DoseState.late;
    return DoseState.missed;
  }

  /// Whether this entry belongs in an adherence denominator at [reference].
  bool get isDue {
    return !slot.scheduledAt.isAfter(referenceNow);
  }

  DateTime get referenceNow => now;
}

/// The four parts of the day used by Today.
enum DosePeriod { morning, midday, evening, night }

/// Resolves display period from a local time.
DosePeriod periodForTime(DateTime time) {
  if (time.hour < 12) return DosePeriod.morning;
  if (time.hour < 17) return DosePeriod.midday;
  if (time.hour < 21) return DosePeriod.evening;
  return DosePeriod.night;
}

/// Calendar-level outcome for one day.
enum DayHistoryStatus { taken, skipped, missed, upcoming, none }

/// A generated day of doses with joined logs and a compact summary.
class DayHistory {
  const DayHistory({
    required this.date,
    required this.entries,
    required this.status,
    required this.takenCount,
    required this.skippedCount,
    required this.missedCount,
  });

  final DateTime date;
  final List<DoseEntry> entries;
  final DayHistoryStatus status;
  final int takenCount;
  final int skippedCount;
  final int missedCount;

  int get dueCount => takenCount + skippedCount + missedCount;
  bool get hasDoses => entries.isNotEmpty;
}

/// Month summary used by the history calendar and report helpers.
class MonthHistory {
  const MonthHistory({
    required this.month,
    required this.days,
    required this.takenCount,
    required this.skippedCount,
    required this.missedCount,
    required this.adherence,
  });

  final DateTime month;
  final List<DayHistory> days;
  final int takenCount;
  final int skippedCount;
  final int missedCount;

  /// Taken divided by all due doses. Null when no dose is due yet.
  final double? adherence;

  DayHistory? dayFor(DateTime date) {
    for (final DayHistory day in days) {
      if (LocalDate.isSameDay(day.date, date)) return day;
    }
    return null;
  }
}
