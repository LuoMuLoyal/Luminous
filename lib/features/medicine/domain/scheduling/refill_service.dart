// Ported from DoseWise (https://github.com/MalicKAbdullah/dosewise),
// commit cc9ac1e. Copyright (c) 2026 Abdullah Malik. MIT License.
//
// Adapted for Luminous: uses a small immutable supply projection rather than
// the full DoseWise Medication model.

import 'schedule.dart';

/// The supply-tracking projection of a medication.
final class MedicationSupply {
  const MedicationSupply({
    required this.medicationId,
    required this.schedule,
    this.currentStock,
    this.lowStockThreshold = defaultLowStockThreshold,
  });

  static const int defaultLowStockThreshold = 5;

  final String medicationId;
  final Schedule schedule;

  /// Units on hand. Null means supply tracking is off.
  final int? currentStock;

  /// When [currentStock] falls to this value or below, supply is "low".
  final int lowStockThreshold;

  bool get tracksStock => currentStock != null;

  bool get isLowStock => tracksStock && currentStock! <= lowStockThreshold;

  MedicationSupply copyWith({
    int? currentStock,
    bool clearCurrentStock = false,
  }) {
    return MedicationSupply(
      medicationId: medicationId,
      schedule: schedule,
      currentStock: clearCurrentStock
          ? null
          : (currentStock ?? this.currentStock),
      lowStockThreshold: lowStockThreshold,
    );
  }
}

/// Pure-Dart supply (refill) transitions. Stock only moves for medications that
/// track it ([MedicationSupply.currentStock] non-null).
final class RefillService {
  const RefillService();

  /// One unit consumed (dose marked taken / as-needed dose logged).
  /// Returns null when nothing changes (tracking off or already empty).
  MedicationSupply? consumeDose(MedicationSupply medication) {
    final stock = medication.currentStock;
    if (stock == null || stock <= 0) return null;
    return medication.copyWith(currentStock: stock - 1);
  }

  /// One unit returned (a taken dose was undone). Returns null when the
  /// medication does not track stock.
  MedicationSupply? returnDose(MedicationSupply medication) {
    final stock = medication.currentStock;
    if (stock == null) return null;
    return medication.copyWith(currentStock: stock + 1);
  }

  /// Adds [units] to the current stock (a refill was picked up). Starts
  /// tracking from zero when tracking was off.
  MedicationSupply refill(MedicationSupply medication, int units) {
    if (units <= 0) {
      throw ArgumentError.value(
        units,
        'units',
        'refill units must be positive',
      );
    }
    return medication.copyWith(
      currentStock: (medication.currentStock ?? 0) + units,
    );
  }

  /// Estimated days of supply left given how many doses a day the schedule
  /// calls for. Null when unknown (tracking off or no daily dose).
  int? daysOfSupplyLeft(MedicationSupply medication) {
    final stock = medication.currentStock;
    if (stock == null) return null;
    final schedule = medication.schedule;
    final double perDay = switch (schedule.type) {
      ScheduleType.weekly =>
        schedule.times.length * schedule.weekdays.length / 7.0,
      ScheduleType.interval =>
        schedule.intervalDays <= 0
            ? 0.0
            : schedule.times.length / schedule.intervalDays,
      ScheduleType.asNeeded => 0.0,
    };
    if (perDay <= 0) return null;
    if (stock <= 0) return 0;
    return stock ~/ perDay;
  }
}
