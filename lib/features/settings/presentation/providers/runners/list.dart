import 'package:luminous/core/providers/channel.dart';
import 'package:luminous/features/settings/domain/entities/runner.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'list.g.dart';

@riverpod
Future<List<RunnerDevice>> runnersList(Ref ref) {
  return unwrapFailure(
    ref.watch(runnersRepositoryProvider).listDevices().run(),
  );
}
