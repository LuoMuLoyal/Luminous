import 'package:luminous/features/record/domain/cycle/cycle_phase.dart';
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

/// Local cycle phase forecast for [date], derived from actual period events
/// over the trailing half year and the upcoming cycle window.
@riverpod
Future<CycleForecast?> importedCyclePhaseForecast(
  Ref ref,
  DateTime date,
) async {
  final day = DateTime(date.year, date.month, date.day);
  final from = day.subtract(const Duration(days: 180));
  final to = day.add(const Duration(days: 60));
  final result = await ref
      .watch(cycleRepositoryProvider)
      .listCycle(from: from, to: to, limit: 200)
      .run();
  final entries = result.fold((failure) => throw failure, (data) => data.items);
  return cycleForecastForDate(date: day, entries: entries);
}
