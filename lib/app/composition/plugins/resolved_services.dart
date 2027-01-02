import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:luminous/app/auth_session_adapter.dart'
    show FeatureAuthSessionGateway;
import 'package:luminous/app/composition/auth/repository.dart';
import 'package:luminous/app/composition/customizer/layout_repository.dart'
    show createHostLayoutRepository, layoutRepositoryProvider;
import 'package:luminous/app/composition/health_context/health_context.dart'
    show createHostHealthContextRepository, healthContextRepositoryProvider;
import 'package:luminous/app/composition/record/record_access.dart'
    show createHostDailyRecordRepository, dailyRecordRepositoryProvider;
import 'package:luminous/app/composition/review/review.dart'
    show createHostReviewRepository, reviewRepositoryProvider;
import 'package:luminous/app/composition/settings/local_model_assistant.dart';
import 'package:luminous/app/composition/snapshot/legal.dart'
    show createHostLegalRepository, legalRepositoryProvider;
import 'package:luminous/app/composition/snapshot/mine.dart'
    show createHostMineRepository, mineRepositoryProvider;
import 'package:luminous/app/composition/snapshot/record.dart'
    show createHostRecordRepository, recordRepositoryProvider;
import 'package:luminous/app/composition/snapshot/today_suggestion.dart';
import 'package:luminous/app/composition/tokens/medicine_workspace.dart'
    show
        createHostMedicineWorkspaceRepository,
        createHostReminderRepository,
        medicineWorkspaceRepositoryProvider,
        reminderRepositoryProvider;
import 'package:luminous/app/composition/tokens/review_dashboard.dart'
    show createHostReviewDashboardRepository, reviewDashboardRepositoryProvider;
import 'package:luminous/core/analytics/product_event_service.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/service.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/i18n/locale.dart';
import 'package:luminous/core/logger/log_level.dart'
    show createHostTalker, talkerProvider, talkerToken;
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/client/contract/client_factory.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/network/client/trace/trace_context.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/core/utils/image_compressor.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/data_access.dart';
import 'package:luminous/features/channels/data/repositories/channels.dart'
    show createHostChannelsRepository, channelsRepositoryProvider;
import 'package:luminous/features/channels/domain/repositories/channels.dart';
import 'package:luminous/features/channels/presentation/providers/data_access.dart'
    show channelsRepositoryToken;
import 'package:luminous/features/connectors/data/repositories/connectors.dart'
    show createHostConnectorsRepository, connectorsRepositoryProvider;
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/features/connectors/presentation/providers/data_access.dart'
    show connectorsRepositoryToken;
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
import 'package:luminous/features/customizer/presentation/providers/services.dart'
    show layoutRepositoryToken;
import 'package:luminous/features/dose/data/datasources/cached.dart'
    show createHostDoseLogRepository, doseLogRepositoryProvider;
import 'package:luminous/features/dose/domain/repositories/log.dart';
import 'package:luminous/features/dose/presentation/providers/data_access.dart'
    show doseLogRepositoryToken;
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:luminous/features/health_context/presentation/providers/services.dart'
    show healthContextRepositoryToken;
import 'package:luminous/features/legal/domain/repositories/documents.dart';
import 'package:luminous/features/legal/presentation/providers/data_access.dart'
    show legalRepositoryToken;
import 'package:luminous/features/medicine/domain/repositories/workspace.dart';
import 'package:luminous/features/medicine/presentation/providers/data_access.dart'
    show medicineWorkspaceRepositoryToken, reminderRepositoryToken;
import 'package:luminous/features/mine/domain/repositories/profile.dart';
import 'package:luminous/features/mine/presentation/providers/data_access.dart'
    show mineRepositoryToken;
import 'package:luminous/features/models/domain/repositories/models.dart';
import 'package:luminous/features/models/presentation/providers/data_access.dart';
import 'package:luminous/features/notification/data/repositories/lucent.dart'
    show createHostNotificationRepository, notificationRepositoryProvider;
import 'package:luminous/features/notification/domain/repositories/notification.dart'
    as notification_domain;
import 'package:luminous/features/notification/presentation/providers/data_access.dart'
    show notificationRepositoryToken;
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart'
    show executablePluginLoaderToken;
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart'
    show recordDailyRepositoryToken, recordRepositoryToken;
import 'package:luminous/features/reminder/domain/repositories/reminder.dart';
import 'package:luminous/features/review/data/repositories/lucent_digest.dart'
    show createHostReviewDigestRepository;
import 'package:luminous/features/review/domain/repositories/dashboard.dart';
import 'package:luminous/features/review/domain/repositories/digest.dart';
import 'package:luminous/features/review/domain/repositories/review.dart';
import 'package:luminous/features/review/presentation/providers/data_access.dart'
    show
        reviewDashboardRepositoryToken,
        reviewDigestRepositoryProvider,
        reviewDigestRepositoryToken,
        reviewRepositoryToken;
import 'package:luminous/features/runners/data/repositories/runners.dart'
    show createHostRunnersRepository, runnersRepositoryProvider;
import 'package:luminous/features/runners/domain/repositories/runners.dart';
import 'package:luminous/features/runners/presentation/providers/data_access.dart'
    show runnersRepositoryToken;
import 'package:luminous/features/safety/data/repositories/check.dart';
import 'package:luminous/features/safety/data/repositories/relations.dart'
    show
        createHostMedicineRelationsRepository,
        medicineRelationsRepositoryProvider;
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/safety/domain/repositories/relations.dart';
import 'package:luminous/features/safety/presentation/providers/services.dart';
import 'package:luminous/features/search/data/repositories/lucent.dart'
    show createHostMedicineSearchRepository, medicineSearchRepositoryProvider;
import 'package:luminous/features/search/domain/repositories/search.dart';
import 'package:luminous/features/search/presentation/providers/data_access.dart'
    show searchRepositoryToken;
import 'package:luminous/features/settings/data/repositories/lucent.dart'
    show createHostUserSettingsRepository, userSettingsRepositoryProvider;
import 'package:luminous/features/settings/domain/repositories/user_settings.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart'
    show userSettingsRepositoryToken;
import 'package:luminous/features/settings/presentation/providers/local_model/services.dart';
import 'package:luminous/features/skills/data/repositories/skills.dart'
    show createHostSkillsRepository, skillsRepositoryProvider;
import 'package:luminous/features/skills/domain/repositories/skills.dart';
import 'package:luminous/features/skills/presentation/providers/data_access.dart'
    show skillsRepositoryToken;
import 'package:luminous/features/today/domain/repositories/dashboard.dart';
import 'package:luminous/features/today/presentation/providers/services.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

/// Resolved local key-value storage capability from the active plugin runtime.
final kvStoreProvider = Provider<KvStore>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresStoragePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.storageCore,
  );
  if (!declaresStoragePlugin) {
    // Legacy catalogs and isolated component tests predate storage-core.
    return KvStore.instance;
  }
  final service = pluginServiceOrNull(ref, kvStoreToken);
  if (service == null) {
    throw StateError('No active plugin provides the storage.kv service');
  }
  return service;
}, name: 'kvStore');

/// Resolved network client factory from the active plugin runtime.
final resolvedNetworkClientFactoryProvider = Provider<LucentClientFactory>((
  ref,
) {
  final service = pluginServiceOrNull(ref, networkClientFactoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the network.client_factory service',
    );
  }
  return service;
}, name: 'resolvedNetworkClientFactory');

/// Resolved host logger from the active plugin runtime.
final resolvedTalkerProvider = Provider<talker_pkg.Talker>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresShellPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.shellCore,
  );
  if (!declaresShellPlugin) {
    return createHostTalker();
  }
  final service = pluginServiceOrNull(ref, talkerToken);
  if (service == null) {
    throw StateError('No active plugin provides the core.logger service');
  }
  return service;
}, name: 'resolvedTalker');

/// Resolved local notification gateway from the active plugin runtime.
final resolvedLocalNotificationGatewayProvider =
    Provider<LocalNotificationGateway>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresNotificationPlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.notificationCore,
      );
      if (!declaresNotificationPlugin) {
        final gateway = LocalNotificationGateway();
        ref.onDispose(gateway.dispose);
        return gateway;
      }
      final service = pluginServiceOrNull(ref, localNotificationGatewayToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the core.local_notifications service',
        );
      }
      return service;
    }, name: 'resolvedLocalNotificationGateway');

/// Resolved executable plugin loader boundary from the active plugin runtime.
final resolvedExecutablePluginLoaderProvider = Provider<ExecutablePluginLoader>(
  (ref) {
    final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
    final declaresPluginsPlugin = entries.any(
      (entry) => entry.directory.id == OfficialPluginIds.pluginsCore,
    );
    if (!declaresPluginsPlugin) {
      return const FailClosedExecutablePluginLoader();
    }
    final service = pluginServiceOrNull(ref, executablePluginLoaderToken);
    if (service == null) {
      throw StateError(
        'No active plugin provides the plugins.executable_loader service',
      );
    }
    return service;
  },
  name: 'resolvedExecutablePluginLoader',
);

/// Resolved medicine relations repository from the active plugin runtime.
final resolvedMedicineRelationsRepositoryProvider =
    Provider<MedicineRelationsRepository>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresSafetyPlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.safetyCore,
      );
      if (!declaresSafetyPlugin) {
        return createHostMedicineRelationsRepository(ref);
      }
      final service = pluginServiceOrNull(
        ref,
        medicineRelationsRepositoryToken,
      );
      if (service == null) {
        throw StateError(
          'No active plugin provides the safety.relations_repository service',
        );
      }
      return service;
    }, name: 'resolvedMedicineRelationsRepository');

/// Resolved connectors repository from the active plugin runtime.
final resolvedConnectorsRepositoryProvider = Provider<ConnectorsRepository>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.connectorsCore,
  );
  if (!declaresPlugin) {
    return createHostConnectorsRepository(ref);
  }
  final service = pluginServiceOrNull(ref, connectorsRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the connectors.repository service',
    );
  }
  return service;
}, name: 'resolvedConnectorsRepository');

/// Resolved skills repository from the active plugin runtime.
final resolvedSkillsRepositoryProvider = Provider<SkillsRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.skillsCore,
  );
  if (!declaresPlugin) {
    return createHostSkillsRepository(ref);
  }
  final service = pluginServiceOrNull(ref, skillsRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the skills.repository service');
  }
  return service;
}, name: 'resolvedSkillsRepository');

/// Resolved runners repository from the active plugin runtime.
final resolvedRunnersRepositoryProvider = Provider<RunnersRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.runnersCore,
  );
  if (!declaresPlugin) {
    return createHostRunnersRepository(ref);
  }
  final service = pluginServiceOrNull(ref, runnersRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the runners.repository service',
    );
  }
  return service;
}, name: 'resolvedRunnersRepository');

/// Resolved channels repository from the active plugin runtime.
final resolvedChannelsRepositoryProvider = Provider<ChannelsRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.channelsCore,
  );
  if (!declaresPlugin) {
    return createHostChannelsRepository(ref);
  }
  final service = pluginServiceOrNull(ref, channelsRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the channels.repository service',
    );
  }
  return service;
}, name: 'resolvedChannelsRepository');

/// Resolved health-context repository from the active plugin runtime.
final resolvedHealthContextRepositoryProvider =
    Provider<HealthContextRepository>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresHealthDataPlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.healthDataCore,
      );
      if (!declaresHealthDataPlugin) {
        return createHostHealthContextRepository(ref);
      }
      final service = pluginServiceOrNull(ref, healthContextRepositoryToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the health.context_repository service',
        );
      }
      return service;
    }, name: 'resolvedHealthContextRepository');

/// Resolved medicine reminder repository from the active plugin runtime.
final resolvedReminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresMedicinePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.medicineCore,
  );
  if (!declaresMedicinePlugin) {
    return createHostReminderRepository(ref);
  }
  final service = pluginServiceOrNull(ref, reminderRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the medicine.reminder_repository service',
    );
  }
  return service;
}, name: 'resolvedReminderRepository');

/// Resolved dose-log repository from the active plugin runtime.
final resolvedDoseLogRepositoryProvider = Provider<DoseLogRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresMedicinePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.medicineCore,
  );
  if (!declaresMedicinePlugin) {
    return createHostDoseLogRepository(ref);
  }
  final service = pluginServiceOrNull(ref, doseLogRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the medicine.dose_log_repository service',
    );
  }
  return service;
}, name: 'resolvedDoseLogRepository');

/// Resolved surface layout repository from the active plugin runtime.
final resolvedLayoutRepositoryProvider = Provider<LayoutRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresCustomizerPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.customizerCore,
  );
  if (!declaresCustomizerPlugin) {
    return createHostLayoutRepository(ref);
  }
  final service = pluginServiceOrNull(ref, layoutRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the customizer.layout_repository service',
    );
  }
  return service;
}, name: 'resolvedLayoutRepository');

/// Resolved medicine search repository from the active plugin runtime.
final resolvedSearchRepositoryProvider = Provider<MedicineSearchRepository>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresSearchPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.searchCore,
  );
  if (!declaresSearchPlugin) {
    return createHostMedicineSearchRepository(ref);
  }
  final service = pluginServiceOrNull(ref, searchRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the search.repository service');
  }
  return service;
}, name: 'resolvedSearchRepository');

/// Resolved user-settings repository from the active plugin runtime.
final resolvedUserSettingsRepositoryProvider = Provider<UserSettingsRepository>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresSettingsPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.settingsCore,
  );
  if (!declaresSettingsPlugin) {
    return createHostUserSettingsRepository(ref);
  }
  final service = pluginServiceOrNull(ref, userSettingsRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the settings.user_settings_repository service',
    );
  }
  return service;
}, name: 'resolvedUserSettingsRepository');

/// Resolved record dashboard repository from the active plugin runtime.
final resolvedRecordRepositoryProvider = Provider<RecordRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresRecordPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.recordCore,
  );
  if (!declaresRecordPlugin) {
    return createHostRecordRepository(ref);
  }
  final service = pluginServiceOrNull(ref, recordRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the record.repository service');
  }
  return service;
}, name: 'resolvedRecordRepository');

/// Resolved legal documents repository from the active plugin runtime.
final resolvedLegalRepositoryProvider = Provider<LegalRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresLegalPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.legalCore,
  );
  if (!declaresLegalPlugin) {
    return createHostLegalRepository(ref);
  }
  final service = pluginServiceOrNull(ref, legalRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the legal.repository service');
  }
  return service;
}, name: 'resolvedLegalRepository');

/// Resolved notification inbox repository from the active plugin runtime.
final resolvedNotificationRepositoryProvider =
    Provider<notification_domain.NotificationRepository>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresNotificationPlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.notificationCore,
      );
      if (!declaresNotificationPlugin) {
        return createHostNotificationRepository(ref);
      }
      final service = pluginServiceOrNull(ref, notificationRepositoryToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the notification.repository service',
        );
      }
      return service;
    }, name: 'resolvedNotificationRepository');

/// Resolved Mine dashboard repository from the active plugin runtime.
final resolvedMineRepositoryProvider = Provider<MineRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresMinePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.mineCore,
  );
  if (!declaresMinePlugin) {
    return createHostMineRepository(ref);
  }
  final service = pluginServiceOrNull(ref, mineRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the mine.repository service');
  }
  return service;
}, name: 'resolvedMineRepository');

/// Resolved health-event review repository from the active plugin runtime.
final resolvedReviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresReviewPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.reviewCore,
  );
  if (!declaresReviewPlugin) {
    return createHostReviewRepository(ref);
  }
  final service = pluginServiceOrNull(ref, reviewRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the review.repository service');
  }
  return service;
}, name: 'resolvedReviewRepository');

/// Resolved review dashboard repository from the active plugin runtime.
final resolvedReviewDashboardRepositoryProvider =
    Provider<ReviewDashboardRepository>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresReviewPlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.reviewCore,
      );
      if (!declaresReviewPlugin) {
        return createHostReviewDashboardRepository(ref);
      }
      final service = pluginServiceOrNull(ref, reviewDashboardRepositoryToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the review.dashboard_repository service',
        );
      }
      return service;
    }, name: 'resolvedReviewDashboardRepository');

/// Resolved review digest repository from the active plugin runtime.
final resolvedReviewDigestRepositoryProvider = Provider<ReviewDigestRepository>(
  (ref) {
    final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
    final declaresReviewPlugin = entries.any(
      (entry) => entry.directory.id == OfficialPluginIds.reviewCore,
    );
    if (!declaresReviewPlugin) {
      return createHostReviewDigestRepository(ref);
    }
    final service = pluginServiceOrNull(ref, reviewDigestRepositoryToken);
    if (service == null) {
      throw StateError(
        'No active plugin provides the review.digest_repository service',
      );
    }
    return service;
  },
  name: 'resolvedReviewDigestRepository',
);

/// Resolved medicine workspace repository from the active plugin runtime.
final resolvedMedicineWorkspaceRepositoryProvider =
    Provider<MedicineWorkspaceRepository>((ref) {
      final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
      final declaresMedicinePlugin = entries.any(
        (entry) => entry.directory.id == OfficialPluginIds.medicineCore,
      );
      if (!declaresMedicinePlugin) {
        return createHostMedicineWorkspaceRepository(ref);
      }
      final service = pluginServiceOrNull(
        ref,
        medicineWorkspaceRepositoryToken,
      );
      if (service == null) {
        throw StateError(
          'No active plugin provides the medicine.workspace_repository service',
        );
      }
      return service;
    }, name: 'resolvedMedicineWorkspaceRepository');

/// Resolved daily-record repository from the active plugin runtime.
final resolvedDailyRecordRepositoryProvider = Provider<DailyRecordRepository>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresRecordPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.recordCore,
  );
  if (!declaresRecordPlugin) {
    return createHostDailyRecordRepository(ref);
  }
  final service = pluginServiceOrNull(ref, recordDailyRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the record.daily_repository service',
    );
  }
  return service;
}, name: 'resolvedDailyRecordRepository');

/// Resolved Today dashboard repository from the active plugin runtime.
final resolvedTodayRepositoryProvider = Provider<TodayRepository>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresTodayPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.todayCore,
  );
  if (!declaresTodayPlugin) {
    return createHostTodayRepository(ref, watch: true);
  }
  final service = pluginServiceOrNull(ref, todayRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the today.repository service');
  }
  return service;
}, name: 'resolvedTodayRepository');

/// Resolved image compression capability from the active plugin runtime.
final imageCompressionProvider = Provider<ImageCompressionService>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresStoragePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.storageCore,
  );
  if (!declaresStoragePlugin) {
    return const HostImageCompressionService(dataSaverEnabled: _falseDataSaver);
  }
  final service = pluginServiceOrNull(ref, imageCompressionToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the media.image_compression service',
    );
  }
  return service;
}, name: 'imageCompression');

bool _falseDataSaver() => false;

/// Resolved local SQLite database from the active plugin runtime.
final resolvedDatabaseProvider = Provider<AppDatabase>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresStoragePlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.storageCore,
  );
  if (!declaresStoragePlugin) {
    final database = AppDatabase();
    ref.onDispose(database.close);
    return database;
  }
  final service = pluginServiceOrNull(ref, databaseToken);
  if (service == null) {
    throw StateError('No active plugin provides the storage.database service');
  }
  return service;
}, name: 'resolvedDatabase');

/// Resolved product event analytics service from the active plugin runtime.
final resolvedProductEventServiceProvider = Provider<ProductEventService>((
  ref,
) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresAnalyticsPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.analyticsCore,
  );
  if (!declaresAnalyticsPlugin) {
    return createHostProductEventService(
      api: ref.read(lucentClientProvider).productEvents,
      pendingSyncDao: ref.read(pendingSyncDaoProvider),
      syncWorker: ref.read(syncWorkerProvider),
    );
  }
  final service = pluginServiceOrNull(ref, productEventServiceToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the analytics.product_events service',
    );
  }
  return service;
}, name: 'resolvedProductEventService');

/// Resolved session token store from the active plugin runtime.
final resolvedSessionStoreProvider = Provider<LucentSessionStore>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresAuthPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.authCore,
  );
  if (!declaresAuthPlugin) {
    return SecureLucentSessionStore(
      fallbackStore: KvStoreLucentSessionStore(
        ref.watch(kvStoreServiceProvider),
      ),
    );
  }
  final service = pluginServiceOrNull(ref, sessionStoreToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the auth.session_store service',
    );
  }
  return service;
}, name: 'resolvedSessionStore');

/// Resolved account/session gateway from the active plugin runtime.
final resolvedAuthGatewayProvider = Provider<AuthSessionGateway>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresAuthPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.authCore,
  );
  if (!declaresAuthPlugin) {
    return FeatureAuthSessionGateway(ref.watch(authRepositoryProvider));
  }
  final service = pluginServiceOrNull(ref, authGatewayToken);
  if (service == null) {
    throw StateError('No active plugin provides the auth.gateway service');
  }
  return service;
}, name: 'resolvedAuthGateway');

/// Resolved offline sync worker from the active plugin runtime.
final resolvedSyncWorkerProvider = Provider<SyncWorker>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresSyncPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.syncCore,
  );
  if (!declaresSyncPlugin) {
    final worker = createHostSyncWorker(ref);
    startSyncWorker(worker);
    ref.onDispose(worker.stop);
    return worker;
  }
  final service = pluginServiceOrNull(ref, syncWorkerToken);
  if (service == null) {
    throw StateError('No active plugin provides the sync.worker service');
  }
  return service;
}, name: 'resolvedSyncWorker');

/// Resolved on-device assistant runtime from the plugin runtime.
final resolvedLocalAssistantProvider = Provider<LocalAssistant>((ref) {
  final entries = pluginEntriesWithFallback(ref.watch(pluginsListProvider));
  final declaresModelsPlugin = entries.any(
    (entry) => entry.directory.id == OfficialPluginIds.modelsCore,
  );
  if (!declaresModelsPlugin) {
    final assistant = createHostLocalAssistant(ref);
    ref.onDispose(() {
      unawaited(assistant.unload());
    });
    return assistant;
  }
  final service = pluginServiceOrNull(ref, localAssistantToken);
  if (service == null) {
    throw StateError('No active plugin provides the local.assistant service');
  }
  return service;
}, name: 'resolvedLocalAssistant');

/// Resolved assistant conversation repository from the plugin runtime.
final resolvedAssistantRepositoryProvider = Provider<AssistantRepository>((
  ref,
) {
  final service = pluginServiceOrNull(ref, assistantRepositoryToken);
  if (service == null) {
    throw StateError(
      'No active plugin provides the assistant.repository service',
    );
  }
  return service;
}, name: 'resolvedAssistantRepository');

/// Resolved assistant attachment repository from the plugin runtime.
final resolvedAssistantAttachmentsProvider =
    Provider<AssistantAttachmentsRepository>((ref) {
      final service = pluginServiceOrNull(
        ref,
        assistantAttachmentsRepositoryToken,
      );
      if (service == null) {
        throw StateError(
          'No active plugin provides the assistant.attachments service',
        );
      }
      return service;
    }, name: 'resolvedAssistantAttachments');

/// Resolved assistant model configuration repository from the plugin runtime.
final resolvedAssistantModelsProvider = Provider<AssistantModelsRepository>((
  ref,
) {
  final service = pluginServiceOrNull(ref, assistantModelsRepositoryToken);
  if (service == null) {
    throw StateError('No active plugin provides the models.repository service');
  }
  return service;
}, name: 'resolvedAssistantModels');

/// Resolved medication risk-check engine repository from the plugin runtime.
final resolvedSafetyRiskRepositoryProvider =
    Provider<MedicineRiskCheckRepository>((ref) {
      final service = pluginServiceOrNull(ref, safetyRiskRepositoryToken);
      if (service == null) {
        throw StateError(
          'No active plugin provides the safety.risk_repository service',
        );
      }
      return service;
    }, name: 'resolvedSafetyRiskRepository');

/// Binds core auth/session seams to plugin-provided services in the app root.
List<Override> pluginServiceProviderOverrides() => [
  lucentSessionStoreProvider.overrideWith(
    (ref) => ref.watch(resolvedSessionStoreProvider),
  ),
  authSessionGatewayProvider.overrideWith(
    (ref) => ref.watch(resolvedAuthGatewayProvider),
  ),
  syncWorkerProvider.overrideWith(
    (ref) => ref.watch(resolvedSyncWorkerProvider),
  ),
  medicineRiskCheckRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedSafetyRiskRepositoryProvider),
  ),
  assistantRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedAssistantRepositoryProvider),
  ),
  assistantAttachmentsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedAssistantAttachmentsProvider),
  ),
  assistantModelsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedAssistantModelsProvider),
  ),
  localAssistantProvider.overrideWith(
    (ref) => ref.watch(resolvedLocalAssistantProvider),
  ),
  appDatabaseProvider.overrideWith(
    (ref) => ref.watch(resolvedDatabaseProvider),
  ),
  kvStoreServiceProvider.overrideWith((ref) => ref.watch(kvStoreProvider)),
  talkerProvider.overrideWith((ref) => ref.watch(resolvedTalkerProvider)),
  localNotificationGatewayProvider.overrideWith(
    (ref) => ref.watch(resolvedLocalNotificationGatewayProvider),
  ),
  todayRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedTodayRepositoryProvider),
  ),
  dailyRecordRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedDailyRecordRepositoryProvider),
  ),
  medicineWorkspaceRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedMedicineWorkspaceRepositoryProvider),
  ),
  reviewRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedReviewRepositoryProvider),
  ),
  reviewDashboardRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedReviewDashboardRepositoryProvider),
  ),
  reviewDigestRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedReviewDigestRepositoryProvider),
  ),
  mineRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedMineRepositoryProvider),
  ),
  notificationRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedNotificationRepositoryProvider),
  ),
  legalRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedLegalRepositoryProvider),
  ),
  recordRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedRecordRepositoryProvider),
  ),
  userSettingsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedUserSettingsRepositoryProvider),
  ),
  medicineRelationsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedMedicineRelationsRepositoryProvider),
  ),
  layoutRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedLayoutRepositoryProvider),
  ),
  medicineSearchRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedSearchRepositoryProvider),
  ),
  healthContextRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedHealthContextRepositoryProvider),
  ),
  reminderRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedReminderRepositoryProvider),
  ),
  doseLogRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedDoseLogRepositoryProvider),
  ),
  channelsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedChannelsRepositoryProvider),
  ),
  runnersRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedRunnersRepositoryProvider),
  ),
  skillsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedSkillsRepositoryProvider),
  ),
  connectorsRepositoryProvider.overrideWith(
    (ref) => ref.watch(resolvedConnectorsRepositoryProvider),
  ),
  productEventServiceProvider.overrideWith(
    (ref) => ref.watch(resolvedProductEventServiceProvider),
  ),
  lucentDioClientProvider.overrideWith((ref) {
    final factory = ref.watch(resolvedNetworkClientFactoryProvider);
    final client = factory.create(
      baseUrl: ref.watch(lucentBaseUrlProvider),
      sessionStore: ref.watch(lucentSessionStoreProvider),
      localeResolver: () =>
          (ref.read(localeControllerProvider).asData?.value ?? AppLocale.system)
              .acceptLanguage,
      onTraceId: (id) {
        TraceContext.lastTraceId = id;
        ref.read(lastTraceIdProvider.notifier).update(id);
      },
    );
    ref.onDispose(client.dispose);
    return client;
  }),
];
