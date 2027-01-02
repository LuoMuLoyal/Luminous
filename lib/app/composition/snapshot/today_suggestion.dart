import 'package:luminous/app/composition/medicine/workspace.dart'
    show reminderRepositoryProvider;
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/features/dose/data/datasources/cached.dart'
    show doseLogRepositoryProvider;
import 'package:luminous/features/notification/data/repositories/lucent.dart'
    show notificationRepositoryProvider;
import 'package:luminous/features/settings/data/repositories/lucent.dart'
    show userSettingsRepositoryProvider;
import 'package:luminous/features/today/data/repositories/lucent.dart';
import 'package:luminous/features/today/domain/repositories/dashboard.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'today_suggestion.g.dart';

/// Composition-root glue for the today dashboard repository.
///
/// `today/data/` may not import another feature's `data/` layer, so the
/// aggregation is wired here — every dependency below is a provider that
/// exposes a domain repository interface. The data provider file re-exports
/// [todayRepositoryProvider].
TodayRepository createHostTodayRepository(Ref ref, {bool watch = false}) {
  return LucentTodayRepository(
    fetchHealthContextSnapshot: () =>
        ref.read(healthContextSnapshotProvider.future),
    dailyRecordRepository: watch
        ? ref.watch(dailyRecordRepositoryProvider)
        : ref.read(dailyRecordRepositoryProvider),
    doseLogRepository: watch
        ? ref.watch(doseLogRepositoryProvider)
        : ref.read(doseLogRepositoryProvider),
    userSettingsRepository: watch
        ? ref.watch(userSettingsRepositoryProvider)
        : ref.read(userSettingsRepositoryProvider),
    reminderRepository: watch
        ? ref.watch(reminderRepositoryProvider)
        : ref.read(reminderRepositoryProvider),
    notificationRepository: watch
        ? ref.watch(notificationRepositoryProvider)
        : ref.read(notificationRepositoryProvider),
    talker: watch ? ref.watch(talkerProvider) : ref.read(talkerProvider),
  );
}

@riverpod
TodayRepository todayRepository(Ref ref) =>
    createHostTodayRepository(ref, watch: true);
