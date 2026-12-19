/// One medicine row with optional stock fields (`GET /meds/stock`).
class MedStockItem {
  const MedStockItem({
    required this.medId,
    required this.name,
    this.strength,
    this.stock,
    this.total,
    this.refillAt,
    this.updatedAt,
  });

  final String medId;
  final String name;
  final String? strength;
  final int? stock;
  final int? total;
  final DateTime? refillAt;
  final DateTime? updatedAt;
}

class MedStockListData {
  const MedStockListData({required this.items});

  final List<MedStockItem> items;
}

/// One dated phase of a taper plan.
class TaperPhase {
  const TaperPhase({
    required this.dose,
    required this.unit,
    this.days,
    this.startDate,
    this.endDate,
  });

  final double dose;
  final String unit;
  final int? days;
  final DateTime? startDate;
  final DateTime? endDate;
}

class TaperData {
  const TaperData({
    required this.medId,
    required this.phases,
    this.startDate,
  });

  final String medId;
  final DateTime? startDate;
  final List<TaperPhase> phases;
}

class DoseHistoryDay {
  const DoseHistoryDay({
    required this.date,
    required this.taken,
    required this.skipped,
    required this.missed,
    required this.planned,
  });

  final DateTime date;
  final int taken;
  final int skipped;
  final int missed;
  final int planned;
}

class DoseHistoryTotals {
  const DoseHistoryTotals({
    required this.taken,
    required this.skipped,
    required this.missed,
    required this.planned,
  });

  final int taken;
  final int skipped;
  final int missed;
  final int planned;
}

class DoseHistoryData {
  const DoseHistoryData({
    required this.month,
    required this.days,
    required this.totals,
    this.adherence,
  });

  final DateTime month;
  final List<DoseHistoryDay> days;
  final DoseHistoryTotals totals;
  final double? adherence;
}

class SaveStockInput {
  const SaveStockInput({required this.stock, this.total, this.refillAt});

  final int stock;
  final int? total;
  final DateTime? refillAt;
}

class TaperPhaseInput {
  const TaperPhaseInput({required this.dose, required this.unit, this.days});

  final double dose;
  final String unit;
  final int? days;
}

class SaveTaperInput {
  const SaveTaperInput({required this.startDate, required this.phases});

  final DateTime startDate;
  final List<TaperPhaseInput> phases;
}
