import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/auth_session_adapter.dart'
    show FeatureAuthSessionGateway;
import 'package:luminous/app/composition/auth/repository.dart';
import 'package:luminous/app/composition/customizer/layout_repository.dart'
    show createHostLayoutRepository;
import 'package:luminous/app/composition/health_context/health_context.dart'
    show createHostHealthContextRepository;
import 'package:luminous/app/composition/record/record_access.dart'
    show createHostDailyRecordRepository;
import 'package:luminous/app/composition/review/review.dart'
    show createHostReviewRepository;
import 'package:luminous/app/composition/settings/local_model_assistant.dart';
import 'package:luminous/app/composition/snapshot/legal.dart'
    show createHostLegalRepository;
import 'package:luminous/app/composition/snapshot/mine.dart'
    show createHostMineRepository;
import 'package:luminous/app/composition/snapshot/record.dart'
    show createHostRecordRepository;
import 'package:luminous/app/composition/snapshot/today_suggestion.dart';
import 'package:luminous/app/composition/tokens/medicine_workspace.dart'
    show createHostMedicineWorkspaceRepository, createHostReminderRepository;
import 'package:luminous/app/composition/tokens/review_dashboard.dart'
    show createHostReviewDashboardRepository;
import 'package:luminous/core/analytics/product_event_service.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/auth/session_snapshot.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/service.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/client/contract/client_factory.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/plugins/host_services.dart';
import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/core/utils/image_compressor.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/data_access.dart';
import 'package:luminous/features/channels/data/repositories/channels.dart'
    show createHostChannelsRepository;
import 'package:luminous/features/channels/presentation/providers/data_access.dart'
    show channelsRepositoryToken;
import 'package:luminous/features/connectors/data/repositories/connectors.dart'
    show createHostConnectorsRepository;
import 'package:luminous/features/connectors/presentation/providers/data_access.dart'
    show connectorsRepositoryToken;
import 'package:luminous/features/customizer/presentation/providers/services.dart'
    show layoutRepositoryToken;
import 'package:luminous/features/dose/data/datasources/cached.dart'
    show createHostDoseLogRepository;
import 'package:luminous/features/dose/presentation/providers/data_access.dart'
    show doseLogRepositoryToken;
import 'package:luminous/features/health_context/presentation/providers/services.dart'
    show healthContextRepositoryToken;
import 'package:luminous/features/legal/presentation/providers/data_access.dart'
    show legalRepositoryToken;
import 'package:luminous/features/medicine/presentation/providers/data_access.dart'
    show medicineWorkspaceRepositoryToken, reminderRepositoryToken;
import 'package:luminous/features/mine/presentation/providers/data_access.dart'
    show mineRepositoryToken;
import 'package:luminous/features/models/domain/repositories/models.dart';
import 'package:luminous/features/models/presentation/providers/data_access.dart';
import 'package:luminous/features/notification/data/repositories/lucent.dart'
    show createHostNotificationRepository;
import 'package:luminous/features/notification/presentation/providers/data_access.dart'
    show notificationRepositoryToken;
import 'package:luminous/features/plugins/data/executable_loader.dart'
    show JsExecutablePluginLoader;
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart'
    show executablePluginLoaderToken;
import 'package:luminous/features/record/presentation/providers/data_access.dart'
    show recordDailyRepositoryToken, recordRepositoryToken;
import 'package:luminous/features/review/data/repositories/lucent_digest.dart'
    show createHostReviewDigestRepository;
import 'package:luminous/features/review/presentation/providers/data_access.dart'
    show
        reviewDashboardRepositoryToken,
        reviewDigestRepositoryToken,
        reviewRepositoryToken;
import 'package:luminous/features/runners/data/repositories/runners.dart'
    show createHostRunnersRepository;
import 'package:luminous/features/runners/presentation/providers/data_access.dart'
    show runnersRepositoryToken;
import 'package:luminous/features/safety/data/datasources/check_remote.dart';
import 'package:luminous/features/safety/data/mappers/check.dart';
import 'package:luminous/features/safety/data/repositories/check.dart';
import 'package:luminous/features/safety/data/repositories/relations.dart'
    show createHostMedicineRelationsRepository;
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/safety/presentation/providers/services.dart'
    show medicineRelationsRepositoryToken, safetyRiskRepositoryToken;
import 'package:luminous/features/search/data/repositories/lucent.dart'
    show createHostMedicineSearchRepository;
import 'package:luminous/features/search/presentation/providers/data_access.dart'
    show searchRepositoryToken;
import 'package:luminous/features/settings/data/repositories/lucent.dart'
    show createHostUserSettingsRepository;
import 'package:luminous/features/settings/presentation/providers/data_access.dart'
    show userSettingsRepositoryToken;
import 'package:luminous/features/settings/presentation/providers/local_model/services.dart';
import 'package:luminous/features/skills/data/repositories/skills.dart'
    show createHostSkillsRepository;
import 'package:luminous/features/skills/presentation/providers/data_access.dart'
    show skillsRepositoryToken;
import 'package:luminous/features/today/presentation/providers/services.dart';
import 'package:luminous/shared/domain/failure.dart';

void _bindStorageService(PluginContext context, Ref ref) {
  AppDatabase? database;
  context
    ..provide(kvStoreToken, const DeferredKvStoreService())
    ..provideLazy(databaseToken, () => database ??= AppDatabase())
    ..provide(
      imageCompressionToken,
      HostImageCompressionService(
        dataSaverEnabled: () {
          try {
            return context.runtime
                    .service(kvStoreToken)
                    .getOrNull<String>(
                      PrefKeys.settingsDataStorageImageQuality,
                    ) ==
                'dataSaver';
          } on Object {
            return false;
          }
        },
      ),
    );
  context.addDisposer(() {
    final created = database;
    if (created != null) unawaited(created.close());
  });
}

class _LazyAuthSessionGateway implements AuthSessionGateway {
  _LazyAuthSessionGateway(this._ref);

  final Ref _ref;

  AuthSessionGateway get _delegate =>
      FeatureAuthSessionGateway(_ref.read(authRepositoryProvider));

  @override
  TaskEither<LucentFailure, SessionUserSnapshot> fetchAccount() =>
      _delegate.fetchAccount();

  @override
  TaskEither<LucentFailure, SessionSnapshot> refreshSession({
    required String refreshToken,
  }) => _delegate.refreshSession(refreshToken: refreshToken);

  @override
  TaskEither<LucentFailure, void> logout() => _delegate.logout();
}

void _bindAssistantServices(PluginContext context, Ref ref) {
  LucentAssistantRepository? created;
  LucentAssistantRepository resolve() => created ??= LucentAssistantRepository(
    dataSource: ref.read(assistantRemoteDataSourceProvider),
  );
  context
    ..provideLazy<AssistantRepository>(assistantRepositoryToken, resolve)
    ..provideLazy<AssistantAttachmentsRepository>(
      assistantAttachmentsRepositoryToken,
      resolve,
    );
}

void _bindModelsService(PluginContext context, Ref ref) {
  context.provideLazy<AssistantModelsRepository>(
    assistantModelsRepositoryToken,
    () => LucentAssistantModelsRepository(
      api: ref.read(lucentClientProvider).userModels,
    ),
  );
  LocalAssistant? assistant;
  context.provideLazy(localAssistantToken, () {
    final created = createHostLocalAssistant(ref, watch: false);
    assistant = created;
    return created;
  });
  context.addDisposer(() {
    final created = assistant;
    if (created != null) unawaited(created.unload());
  });
}

MedicineRiskCheckRepository _createSafetyRiskRepository(Ref ref) {
  final client = ref.read(lucentClientProvider);
  return LucentMedicineRiskCheckRepository(
    remoteDataSource: MedicineRiskCheckRemoteDataSource(
      api: client.safety,
      mapper: const MedicineRiskCheckMapper(),
    ),
  );
}

void _bindSafetyService(PluginContext context, Ref ref) {
  context
    ..provideLazy(
      safetyRiskRepositoryToken,
      () => _createSafetyRiskRepository(ref),
    )
    ..provideLazy(
      medicineRelationsRepositoryToken,
      () => createHostMedicineRelationsRepository(ref, watch: false),
    );
}

void _bindShellService(PluginContext context, Ref ref) {
  context.provide(talkerToken, createHostTalker());
}

void _bindLegalService(PluginContext context, Ref ref) {
  context.provideLazy(
    legalRepositoryToken,
    () => createHostLegalRepository(ref, watch: false),
  );
}

void _bindNotificationRepository(PluginContext context, Ref ref) {
  context.provideLazy(
    notificationRepositoryToken,
    () => createHostNotificationRepository(ref, watch: false),
  );
}

void _bindNotificationService(PluginContext context, Ref ref) {
  LocalNotificationGateway? gateway;
  context.provideLazy(localNotificationGatewayToken, () {
    final created = LocalNotificationGateway();
    gateway = created;
    return created;
  });
  context.addDisposer(() => gateway?.dispose());
}

void _bindCustomizerService(PluginContext context, Ref ref) {
  context.provideLazy(
    layoutRepositoryToken,
    () => createHostLayoutRepository(ref, watch: false),
  );
}

void _bindSearchService(PluginContext context, Ref ref) {
  context.provideLazy(
    searchRepositoryToken,
    () => createHostMedicineSearchRepository(ref, watch: false),
  );
}

void _bindPluginsService(PluginContext context, Ref ref) {
  context.provide(executablePluginLoaderToken, JsExecutablePluginLoader());
}

void _bindSettingsService(PluginContext context, Ref ref) {
  context.provideLazy(
    userSettingsRepositoryToken,
    () => createHostUserSettingsRepository(ref, watch: false),
  );
}

void _bindMineService(PluginContext context, Ref ref) {
  context.provideLazy(
    mineRepositoryToken,
    () => createHostMineRepository(ref, watch: false),
  );
}

void _bindReviewService(PluginContext context, Ref ref) {
  context
    ..provideLazy(
      reviewRepositoryToken,
      () => createHostReviewRepository(ref, watch: false),
    )
    ..provideLazy(
      reviewDashboardRepositoryToken,
      () => createHostReviewDashboardRepository(ref, watch: false),
    )
    ..provideLazy(
      reviewDigestRepositoryToken,
      () => createHostReviewDigestRepository(ref, watch: false),
    );
}

void _bindMedicineService(PluginContext context, Ref ref) {
  context
    ..provideLazy(
      medicineWorkspaceRepositoryToken,
      () => createHostMedicineWorkspaceRepository(ref, watch: false),
    )
    ..provideLazy(
      reminderRepositoryToken,
      () => createHostReminderRepository(ref, watch: false),
    )
    ..provideLazy(
      doseLogRepositoryToken,
      () => createHostDoseLogRepository(ref, watch: false),
    );
}

void _bindHealthDataService(PluginContext context, Ref ref) {
  context.provideLazy(
    healthContextRepositoryToken,
    () => createHostHealthContextRepository(ref, watch: false),
  );
}

void _bindConnectorsService(PluginContext context, Ref ref) {
  context.provideLazy(
    connectorsRepositoryToken,
    () => createHostConnectorsRepository(ref, watch: false),
  );
}

void _bindSkillsService(PluginContext context, Ref ref) {
  context.provideLazy(
    skillsRepositoryToken,
    () => createHostSkillsRepository(ref, watch: false),
  );
}

void _bindRunnersService(PluginContext context, Ref ref) {
  context.provideLazy(
    runnersRepositoryToken,
    () => createHostRunnersRepository(ref, watch: false),
  );
}

void _bindChannelsService(PluginContext context, Ref ref) {
  context.provideLazy(
    channelsRepositoryToken,
    () => createHostChannelsRepository(ref, watch: false),
  );
}

void _bindRecordService(PluginContext context, Ref ref) {
  context
    ..provideLazy(
      recordDailyRepositoryToken,
      () => createHostDailyRecordRepository(ref, watch: false),
    )
    ..provideLazy(
      recordRepositoryToken,
      () => createHostRecordRepository(ref, watch: false),
    );
}

void _bindTodayService(PluginContext context, Ref ref) {
  context.provideLazy(
    todayRepositoryToken,
    () => createHostTodayRepository(ref, watch: false),
  );
}

void _bindAnalyticsService(PluginContext context, Ref ref) {
  context.provideLazy(productEventServiceToken, () {
    final api = ref.read(lucentClientProvider).productEvents;
    final pendingSyncDao = ref.read(pendingSyncDaoProvider);
    final syncWorker = ref.read(syncWorkerProvider);
    return createHostProductEventService(
      api: api,
      pendingSyncDao: pendingSyncDao,
      syncWorker: syncWorker,
    );
  });
}

void _bindNetworkService(PluginContext context, Ref ref) {
  context.provide(networkClientFactoryToken, const HostLucentClientFactory());
}

void _bindSyncService(PluginContext context, Ref ref) {
  SyncWorker? created;
  context.provideLazy(syncWorkerToken, () {
    final worker = createHostSyncWorker(
      ref,
      preferences: context.runtime.service(kvStoreToken),
      watch: false,
    );
    startSyncWorker(worker);
    created = worker;
    return worker;
  });
  context.addDisposer(() => created?.stop());
}

void _bindAuthServices(PluginContext context, Ref ref) {
  final storage = context.runtime.service(kvStoreToken);
  context
    ..provide(
      sessionStoreToken,
      SecureLucentSessionStore(
        fallbackStore: KvStoreLucentSessionStore(storage),
      ),
    )
    ..provide(authGatewayToken, _LazyAuthSessionGateway(ref));
}

/// Builtin host services provided as typed plugin services. Tests and host
/// variants can override this provider to swap providers.
final hostPluginServiceBindersProvider = Provider<List<HostServiceBinding>>(
  (ref) => [
    const HostServiceBinding(
      pluginId: OfficialPluginIds.storageCore,
      bind: _bindStorageService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.syncCore,
      bind: _bindSyncService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.safetyCore,
      bind: _bindSafetyService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.authCore,
      bind: _bindAuthServices,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.assistantCore,
      bind: _bindAssistantServices,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.modelsCore,
      bind: _bindModelsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.networkCore,
      bind: _bindNetworkService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.analyticsCore,
      bind: _bindAnalyticsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.shellCore,
      bind: _bindShellService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.notificationCore,
      bind: _bindNotificationService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.notificationCore,
      bind: _bindNotificationRepository,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.todayCore,
      bind: _bindTodayService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.recordCore,
      bind: _bindRecordService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.medicineCore,
      bind: _bindMedicineService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.reviewCore,
      bind: _bindReviewService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.mineCore,
      bind: _bindMineService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.legalCore,
      bind: _bindLegalService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.settingsCore,
      bind: _bindSettingsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.pluginsCore,
      bind: _bindPluginsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.healthDataCore,
      bind: _bindHealthDataService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.connectorsCore,
      bind: _bindConnectorsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.skillsCore,
      bind: _bindSkillsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.runnersCore,
      bind: _bindRunnersService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.channelsCore,
      bind: _bindChannelsService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.customizerCore,
      bind: _bindCustomizerService,
    ),
    const HostServiceBinding(
      pluginId: OfficialPluginIds.searchCore,
      bind: _bindSearchService,
    ),
  ],
  name: 'hostPluginServiceBinders',
);
