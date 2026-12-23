// Vendored from DevMostafaHegazy/medication-tracker (MIT License).
// Source: lib/domain/usecases/taper_phase_resolver.dart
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
// Adapted for Luminous: pure resolver kept verbatim; only an attribution header
// was added.
import 'medication.dart';

/// A phase mapped onto concrete calendar dates.
class DatedPhase {
  const DatedPhase({
    required this.phase,
    required this.index,
    required this.start,
    required this.endExclusive,
  });

  final MedicationPhase phase;
  final int index;
  final DateTime start;
  final DateTime? endExclusive;

  DateTime? get lastDay {
    final end = endExclusive;
    if (end == null) return null;
    return end.subtract(const Duration(days: 1));
  }

  bool includes(DateTime day) {
    final DateTime date = LocalDate.dayOnlyLocal(day);
    if (date.isBefore(start)) return false;
    if (endExclusive == null) return true;
    return date.isBefore(endExclusive!);
  }
}

/// Pure taper math: phase boundaries, ongoing phases, pauses and end dates.
abstract final class TaperPhaseResolver {
  /// Resolves the phase for [date], respecting pause/finish state and end date.
  ///
  /// The start date and end date are both inclusive. Returns null before the
  /// start date, after a finite final phase, after the end date, or when the
  /// medication is paused/finished on or before [date].
  static DatedPhase? phaseAt(Medication medication, DateTime date) {
    final DateTime day = LocalDate.dayOnlyLocal(date);
    final DateTime start = LocalDate.dayOnlyLocal(medication.startDate);
    if (day.isBefore(start)) return null;
    if (medication.endDate != null) {
      final DateTime end = LocalDate.dayOnlyLocal(medication.endDate!);
      if (day.isAfter(end)) return null;
    }
    if (medication.status != MedicationStatus.active) {
      final DateTime? changed = medication.statusChangedAt;
      if (changed == null || !day.isBefore(LocalDate.dayOnlyLocal(changed))) {
        return null;
      }
    }
    if (medication.phases.isEmpty) return null;

    DateTime cursor = start;
    for (int index = 0; index < medication.phases.length; index++) {
      final MedicationPhase phase = medication.phases[index];
      final int? duration = phase.durationDays;
      final DateTime? endExclusive = duration == null
          ? null
          : cursor.add(Duration(days: duration));
      if (endExclusive == null || day.isBefore(endExclusive)) {
        if (!day.isBefore(cursor)) {
          return DatedPhase(
            phase: phase,
            index: index,
            start: cursor,
            endExclusive: endExclusive,
          );
        }
        return null;
      }
      cursor = endExclusive;
    }
    return null;
  }

  /// Index of the phase at [date], or null when no phase is active.
  static int? phaseIndexAt(Medication medication, DateTime date) {
    return phaseAt(medication, date)?.index;
  }

  /// Full visual timeline, including dates before and after today.
  static List<DatedPhase> timeline(Medication medication) {
    final List<DatedPhase> result = <DatedPhase>[];
    DateTime cursor = LocalDate.dayOnlyLocal(medication.startDate);
    for (int index = 0; index < medication.phases.length; index++) {
      final MedicationPhase phase = medication.phases[index];
      final DateTime? endExclusive = phase.durationDays == null
          ? null
          : cursor.add(Duration(days: phase.durationDays!));
      result.add(
        DatedPhase(
          phase: phase,
          index: index,
          start: cursor,
          endExclusive: endExclusive,
        ),
      );
      if (endExclusive == null) break;
      cursor = endExclusive;
    }
    return result;
  }

  /// The current phase displayed on Today, or null when inactive.
  static DatedPhase? currentPhase(Medication medication, {DateTime? now}) {
    return phaseAt(medication, now ?? DateTime.now());
  }
}
