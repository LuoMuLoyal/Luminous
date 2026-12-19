import 'package:luminous/features/record/domain/entities/extensions/cycle_entry.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cycle.g.dart';

/// Cycle events covering [month] plus the adjacent-week cells shown by the
/// calendar grid. The range stays well within the backend's 366-day cap.
@riverpod
Future<List<CycleEntry>> importedCycleEvents(Ref ref, DateTime month) async {
  final first = DateTime(month.year, month.month, 1);
  final nextMonth = DateTime(month.year, month.month + 1, 1);
  final from = first.subtract(const Duration(days: 7));
  final to = nextMonth.add(const Duration(days: 7));
  final result = await ref
      .watch(cycleRepositoryProvider)
      .listCycle(from: from, to: to, limit: 200)
      .run();
  return result.fold((failure) => throw failure, (data) => data.items);
}
