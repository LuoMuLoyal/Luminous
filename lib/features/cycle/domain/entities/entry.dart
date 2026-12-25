/// Kind of cycle event stored by Lucent `cycle`.
enum CycleEntryType { period, symptoms, intimacy, fertile }

/// Flow intensity for a period event.
enum CycleFlow { none, light, medium, heavy }

/// One user-private cycle event.
class CycleEntry {
  const CycleEntry({
    required this.id,
    required this.date,
    required this.type,
    required this.symptoms,
    required this.predicted,
    required this.uncertain,
    required this.createdAt,
    required this.updatedAt,
    this.flow,
  });

  final String id;
  final DateTime date;
  final CycleEntryType type;
  final CycleFlow? flow;
  final List<String> symptoms;
  final bool predicted;
  final bool uncertain;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class CycleListData {
  const CycleListData({required this.items, required this.total});

  final List<CycleEntry> items;
  final int total;
}

class CreateCycleInput {
  const CreateCycleInput({
    required this.date,
    required this.type,
    this.flow,
    this.symptoms,
    this.predicted,
    this.uncertain,
  });

  final DateTime date;
  final CycleEntryType type;
  final CycleFlow? flow;
  final List<String>? symptoms;
  final bool? predicted;
  final bool? uncertain;
}

/// Full replacement payload for `PATCH /cycle/:id`.
class UpdateCycleInput {
  const UpdateCycleInput({
    required this.date,
    required this.type,
    required this.symptoms,
    required this.predicted,
    required this.uncertain,
    this.flow,
  });

  final DateTime date;
  final CycleEntryType type;
  final CycleFlow? flow;
  final List<String> symptoms;
  final bool predicted;
  final bool uncertain;
}
