/// One lightweight habit tracked by Lucent `habit`.
class HabitEntry {
  const HabitEntry({
    required this.id,
    required this.name,
    required this.targetPerDay,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int targetPerDay;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// One day's count for a habit.
class HabitCheckinEntry {
  const HabitCheckinEntry({
    required this.habitId,
    required this.date,
    required this.count,
  });

  final String habitId;
  final DateTime date;
  final int count;
}

class HabitListData {
  const HabitListData({required this.items, required this.total});

  final List<HabitEntry> items;
  final int total;
}

class HabitCheckinListData {
  const HabitCheckinListData({required this.items, required this.total});

  final List<HabitCheckinEntry> items;
  final int total;
}

class CreateHabitInput {
  const CreateHabitInput({required this.name, this.targetPerDay, this.active});

  final String name;
  final int? targetPerDay;
  final bool? active;
}

class UpdateHabitInput {
  const UpdateHabitInput({
    required this.name,
    required this.targetPerDay,
    required this.active,
  });

  final String name;
  final int targetPerDay;
  final bool active;
}
