import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/features/record/data/repositories/lucent.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/dashboard_view_assembler.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';
import 'package:luminous/features/record/presentation/mappers/dashboard_assembler.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'record.g.dart';

/// Composition-root glue for the record feature.
///
/// The repository wiring lives here (not in `data/`) because it has to inject
/// an `application/` dependency — `data/` may only depend on its own feature's
/// `domain/` plus `core/network` / `core/database` / `core/storage`.

@riverpod
RecordDashboardViewAssembler recordDashboardViewAssembler(Ref ref) =>
    const RecordDashboardAssembler();

RecordRepository createHostRecordRepository(Ref ref, {bool watch = true}) {
  final DailyRecordRepository dailyRecordRepo = watch
      ? ref.watch(dailyRecordRepositoryProvider)
      : ref.read(dailyRecordRepositoryProvider);
  return LucentRecordRepository(
    dailyRecordRepo: dailyRecordRepo,
    viewAssembler: watch
        ? ref.watch(recordDashboardViewAssemblerProvider)
        : ref.read(recordDashboardViewAssemblerProvider),
  );
}

@riverpod
RecordRepository recordRepository(Ref ref) => createHostRecordRepository(ref);
