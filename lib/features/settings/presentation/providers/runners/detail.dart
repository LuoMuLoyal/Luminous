import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:luminous/features/settings/presentation/providers/runners/list.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'detail.g.dart';

@riverpod
Future<RunnerDevice?> runnerById(Ref ref, String id) async {
  try {
    return await unwrapFailure(
      ref.watch(runnersRepositoryProvider).getById(id).run(),
    );
  } catch (_) {
    final list = await ref.watch(runnersListProvider.future);
    for (final item in list) {
      if (item.id == id) return item;
    }
    return null;
  }
}

@riverpod
Future<RunnerDirListing> runnerDirectory(
  Ref ref,
  String runnerId,
  String path,
) {
  return unwrapFailure(
    ref
        .watch(runnersRepositoryProvider)
        .listDirectory(runnerId: runnerId, path: path)
        .run(),
  );
}
