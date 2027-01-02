import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/app/composition/tokens/medicine_style.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/features/dose/presentation/providers/data_access.dart';
import 'package:luminous/features/medicine/data/repositories/lucent_workspace.dart';
import 'package:luminous/features/medicine/domain/repositories/workspace.dart';
import 'package:luminous/features/reminder/data/datasources/remote.dart';
import 'package:luminous/features/reminder/domain/repositories/reminder.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'medicine_workspace.g.dart';

/// 药品工作区的组合根接线（仓储 + 提醒数据源）。
///
/// 仓储需要设计令牌（`tokens/medicine_style.dart`），而 `medicine/data/`
/// 不允许 import 组合根——所以装配落在这一处，由 `data/` 的 provider 文件
/// re-export [medicineWorkspaceRepositoryProvider]。
///
/// 这里同时定义提醒远端数据源：它原本在 `medicine/workspace.dart`，两个文件
/// 互相 export 会成环（arch_guard），合并到一处后两边都用得到。

@riverpod
MedicineReminderRemoteDataSource medicineReminderRemoteDataSource(Ref ref) {
  final api = ref.watch(lucentClientProvider).medicineReminders;
  final dio = ref.watch(lucentDioClientProvider).dio;
  return MedicineReminderRemoteDataSource(api: api, dio: dio);
}

/// Provider for [ReminderRepository] — returns the remote data source
/// which implements the domain interface.
ReminderRepository createHostReminderRepository(Ref ref, {bool watch = true}) {
  return watch
      ? ref.watch(medicineReminderRemoteDataSourceProvider)
      : ref.read(medicineReminderRemoteDataSourceProvider);
}

@riverpod
ReminderRepository reminderRepository(Ref ref) =>
    createHostReminderRepository(ref);

MedicineWorkspaceRepository createHostMedicineWorkspaceRepository(
  Ref ref, {
  bool watch = true,
}) {
  final healthRepo = watch
      ? ref.watch(healthContextRepositoryProvider)
      : ref.read(healthContextRepositoryProvider);
  final doseLogRepository = watch
      ? ref.watch(doseLogRepositoryProvider)
      : ref.read(doseLogRepositoryProvider);
  final reminderRepository = watch
      ? ref.watch(reminderRepositoryProvider)
      : ref.read(reminderRepositoryProvider);
  final workspaceDao = watch
      ? ref.watch(medicineWorkspaceDaoProvider)
      : ref.read(medicineWorkspaceDaoProvider);
  return LucentMedicineWorkspaceRepository(
    healthRepo: healthRepo,
    doseLogRepository: doseLogRepository,
    reminderRepository: reminderRepository,
    workspaceDao: workspaceDao,
    style: const MedicineWorkspaceStyle(),
  );
}

@riverpod
MedicineWorkspaceRepository medicineWorkspaceRepository(Ref ref) =>
    createHostMedicineWorkspaceRepository(ref);
