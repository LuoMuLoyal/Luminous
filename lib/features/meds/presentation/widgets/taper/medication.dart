// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/domain/entities/medication.dart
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
// Adapted for Luminous: pure model file kept verbatim (no framework imports);
// only an attribution header was added.
library;

/// How a medication's doses are distributed through the week.
enum MedicationScheduleType { fixed, interval, weekly }

/// Lifecycle state chosen by the user.
enum MedicationStatus { active, paused, finished }

/// Grouping used by the medications list.
enum MedicationBucket { current, paused, finished }

/// A single taper phase. A steady medication simply has one phase.
class MedicationPhase {
  const MedicationPhase({
    this.id,
    required this.dose,
    required this.unit,
    required this.durationDays,
  });

  final int? id;
  final double dose;
  final String unit;
  final int? durationDays;

  bool get isOngoing => durationDays == null;

  MedicationPhase copyWith({
    int? id,
    double? dose,
    String? unit,
    int? durationDays,
    bool clearId = false,
  }) {
    return MedicationPhase(
      id: clearId ? null : (id ?? this.id),
      dose: dose ?? this.dose,
      unit: unit ?? this.unit,
      durationDays: durationDays ?? this.durationDays,
    );
  }
}

/// Aggregate root for a prescribed medication and its ordered taper phases.
class Medication {
  const Medication({
    this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    required this.status,
    this.statusChangedAt,
    required this.scheduleType,
    this.times = const <int>[],
    this.intervalHours = 8,
    this.weekdays = const <int>{},
    this.pillsRemaining,
    required this.accentIndex,
    this.notes = '',
    this.visitId,
    this.refillAlerted = false,
    required this.phases,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final MedicationStatus status;
  final DateTime? statusChangedAt;
  final MedicationScheduleType scheduleType;
  final List<int> times;
  final int intervalHours;
  final Set<int> weekdays;
  final int? pillsRemaining;
  final int accentIndex;
  final String notes;
  final int? visitId;
  final bool refillAlerted;
  final List<MedicationPhase> phases;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOngoing => endDate == null;

  bool get isTaper => phases.length > 1;

  bool get isPaused => status == MedicationStatus.paused;

  bool get isFinished => status == MedicationStatus.finished;

  bool get hasEnded {
    if (endDate == null) {
      return false;
    }
    final DateTime end = LocalDate.dayOnlyLocal(endDate!);
    return LocalDate.dayOnlyLocal(DateTime.now()).isAfter(end);
  }

  /// The user-facing bucket shown in the medication list.
  MedicationBucket get bucket {
    if (status == MedicationStatus.paused) return MedicationBucket.paused;
    if (status == MedicationStatus.finished || hasEnded) {
      return MedicationBucket.finished;
    }
    return MedicationBucket.current;
  }

  Medication copyWith({
    int? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    MedicationStatus? status,
    DateTime? statusChangedAt,
    bool clearStatusChangedAt = false,
    MedicationScheduleType? scheduleType,
    List<int>? times,
    int? intervalHours,
    Set<int>? weekdays,
    int? pillsRemaining,
    bool clearPills = false,
    int? accentIndex,
    String? notes,
    int? visitId,
    bool clearVisit = false,
    bool? refillAlerted,
    List<MedicationPhase>? phases,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      status: status ?? this.status,
      statusChangedAt: clearStatusChangedAt
          ? null
          : (statusChangedAt ?? this.statusChangedAt),
      scheduleType: scheduleType ?? this.scheduleType,
      times: times ?? this.times,
      intervalHours: intervalHours ?? this.intervalHours,
      weekdays: weekdays ?? this.weekdays,
      pillsRemaining: clearPills
          ? null
          : (pillsRemaining ?? this.pillsRemaining),
      accentIndex: accentIndex ?? this.accentIndex,
      notes: notes ?? this.notes,
      visitId: clearVisit ? null : (visitId ?? this.visitId),
      refillAlerted: refillAlerted ?? this.refillAlerted,
      phases: phases ?? this.phases,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Small date helpers used by domain logic without depending on Flutter widgets.
abstract final class LocalDate {
  static DateTime dayOnlyLocal(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime endOfDayLocal(DateTime value) {
    return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static int minutesOfDay(DateTime value) => value.hour * 60 + value.minute;

  static DateTime atMinutes(DateTime day, int minutes) {
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }
}
