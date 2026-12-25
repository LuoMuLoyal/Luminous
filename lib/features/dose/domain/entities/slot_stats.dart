/// Server-computed daily medication slot statistics.
///
/// Mirrors the backend ObservedMetric contract: only due reminder slots enter
/// [expectedCount], [value] is taken ÷ expected as a percentage, and an empty
/// due set yields [state] unknown with a null value.
class DoseSlotStats {
  const DoseSlotStats({
    required this.value,
    required this.state,
    required this.coverage,
    required this.sources,
    required this.observedCount,
    required this.expectedCount,
    required this.takenCount,
    required this.skippedCount,
    required this.unconfirmedCount,
    required this.overdueUnconfirmedCount,
    required this.windowStart,
    required this.windowEnd,
  });

  final double? value;
  final DoseSlotStatsState state;
  final DoseSlotStatsCoverage coverage;
  final List<String> sources;
  final int observedCount;
  final int? expectedCount;
  final int takenCount;
  final int skippedCount;
  final int unconfirmedCount;
  final int overdueUnconfirmedCount;
  final String windowStart;
  final String windowEnd;
}

enum DoseSlotStatsState { observed, unknown }

enum DoseSlotStatsCoverage { sufficient, partial, none }
