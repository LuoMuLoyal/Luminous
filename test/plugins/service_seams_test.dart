import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:luminous/app/composition/components/registry.dart';
import 'package:luminous/app/composition/customizer/layout_repository.dart'
    show layoutRepositoryProvider;
import 'package:luminous/app/composition/health_context/health_context.dart'
    show healthContextRepositoryProvider;
import 'package:luminous/app/composition/plugins/host_services.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/app/composition/settings/local_model_assistant.dart';
import 'package:luminous/app/composition/snapshot/legal.dart'
    show legalRepositoryProvider;
import 'package:luminous/app/composition/snapshot/record.dart'
    show recordRepositoryProvider;
import 'package:luminous/app/composition/tokens/medicine_workspace.dart'
    show reminderRepositoryProvider;
import 'package:luminous/core/accessibility/settings.dart';
import 'package:luminous/core/analytics/product_event_service.dart';
import 'package:luminous/core/auth/session_gateway.dart';
import 'package:luminous/core/auth/session_snapshot.dart';
import 'package:luminous/core/config/developer_settings.dart';
import 'package:luminous/core/config/feature_flags.dart';
import 'package:luminous/core/database/connection_providers.dart';
import 'package:luminous/core/database/database.dart';
import 'package:luminous/core/database/service.dart';
import 'package:luminous/core/database/sync/worker.dart';
import 'package:luminous/core/i18n/locale.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:luminous/core/network/client/client_providers.dart';
import 'package:luminous/core/network/client/contract/client_factory.dart';
import 'package:luminous/core/network/client/dio_client.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/plugins/host_services.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/core/storage/service.dart';
import 'package:luminous/core/theme/preference.dart';
import 'package:luminous/core/utils/image_compressor.dart';
import 'package:luminous/features/assistant/domain/repositories/assistant.dart';
import 'package:luminous/features/assistant/presentation/providers/data_access.dart';
import 'package:luminous/features/channels/domain/repositories/channels.dart';
import 'package:luminous/features/channels/presentation/providers/data_access.dart'
    show channelsRepositoryProvider, channelsRepositoryToken;
import 'package:luminous/features/connectors/domain/repositories/connectors.dart';
import 'package:luminous/features/connectors/presentation/providers/data_access.dart'
    show connectorsRepositoryProvider, connectorsRepositoryToken;
import 'package:luminous/features/customizer/domain/repositories/layout.dart';
import 'package:luminous/features/customizer/presentation/providers/services.dart'
    show layoutRepositoryToken;
import 'package:luminous/features/dose/domain/repositories/log.dart';
import 'package:luminous/features/dose/presentation/providers/data_access.dart'
    show doseLogRepositoryProvider, doseLogRepositoryToken;
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:luminous/features/health_context/presentation/providers/services.dart'
    show healthContextRepositoryToken;
import 'package:luminous/features/legal/domain/repositories/documents.dart';
import 'package:luminous/features/legal/presentation/providers/data_access.dart'
    show legalRepositoryToken;
import 'package:luminous/features/medicine/domain/repositories/workspace.dart';
import 'package:luminous/features/medicine/presentation/providers/data_access.dart'
    show
        medicineWorkspaceRepositoryProvider,
        medicineWorkspaceRepositoryToken,
        reminderRepositoryToken;
import 'package:luminous/features/mine/domain/repositories/profile.dart';
import 'package:luminous/features/mine/presentation/providers/data_access.dart'
    show mineRepositoryProvider, mineRepositoryToken;
import 'package:luminous/features/models/domain/repositories/models.dart';
import 'package:luminous/features/models/presentation/providers/data_access.dart';
import 'package:luminous/features/notification/domain/repositories/notification.dart';
import 'package:luminous/features/notification/presentation/providers/data_access.dart'
    show notificationRepositoryProvider, notificationRepositoryToken;
import 'package:luminous/features/plugins/data/bundled_catalog.dart';
import 'package:luminous/features/plugins/data/executable_loader.dart';
import 'package:luminous/features/plugins/domain/entities/plugin.dart';
import 'package:luminous/features/plugins/domain/services/plugin_dependencies.dart';
import 'package:luminous/features/plugins/domain/services/plugin_execution.dart';
import 'package:luminous/features/plugins/presentation/providers/list.dart';
import 'package:luminous/features/plugins/presentation/providers/runtime.dart';
import 'package:luminous/features/plugins/presentation/providers/services.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';
import 'package:luminous/features/record/presentation/providers/data_access.dart'
    show
        recordDailyRepositoryToken,
        recordRepositoryToken,
        dailyRecordRepositoryProvider;
import 'package:luminous/features/reminder/domain/repositories/reminder.dart';
import 'package:luminous/features/review/domain/repositories/dashboard.dart';
import 'package:luminous/features/review/domain/repositories/digest.dart';
import 'package:luminous/features/review/domain/repositories/review.dart';
import 'package:luminous/features/review/presentation/providers/data_access.dart'
    show
        reviewDashboardRepositoryProvider,
        reviewDashboardRepositoryToken,
        reviewDigestRepositoryProvider,
        reviewDigestRepositoryToken,
        reviewRepositoryProvider,
        reviewRepositoryToken;
import 'package:luminous/features/runners/domain/repositories/runners.dart';
import 'package:luminous/features/runners/presentation/providers/data_access.dart'
    show runnersRepositoryProvider, runnersRepositoryToken;
import 'package:luminous/features/safety/data/repositories/check.dart';
import 'package:luminous/features/safety/data/repositories/relations.dart'
    show medicineRelationsRepositoryProvider;
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/safety/domain/repositories/relations.dart';
import 'package:luminous/features/safety/presentation/providers/services.dart';
import 'package:luminous/features/search/domain/repositories/search.dart';
import 'package:luminous/features/search/presentation/providers/data_access.dart'
    show medicineSearchRepositoryProvider, searchRepositoryToken;
import 'package:luminous/features/settings/domain/repositories/user_settings.dart';
import 'package:luminous/features/settings/presentation/providers/data_access.dart'
    show userSettingsRepositoryProvider, userSettingsRepositoryToken;
import 'package:luminous/features/settings/presentation/providers/local_model/services.dart';
import 'package:luminous/features/skills/domain/repositories/skills.dart';
import 'package:luminous/features/skills/presentation/providers/data_access.dart'
    show skillsRepositoryProvider, skillsRepositoryToken;
import 'package:luminous/features/today/domain/repositories/dashboard.dart';
import 'package:luminous/features/today/presentation/providers/data_access.dart';
import 'package:luminous/features/today/presentation/providers/services.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart' as talker_pkg;

import '../helpers/kv_test_store.dart';

List<PluginListEntry> _entries({Set<String> disabled = const <String>{}}) {
  return resolvePluginDependencies([
    for (final item in BundledPluginCatalog.items)
      PluginListEntry(
        directory: item,
        enabled: item.defaultEnabled && !disabled.contains(item.id),
      ),
  ]);
}

List<Override> _overrides({
  List<HostServiceBinding> bindings = const [],
  Set<String> disabled = const <String>{},
}) {
  return [
    ...compositionProviderOverrides(),
    hostPluginServiceBindersProvider.overrideWith(
      (ref) => bindings.isEmpty ? _defaultBindings() : bindings,
    ),
    pluginsListProvider.overrideWith(
      (ref) async => _entries(disabled: disabled),
    ),
  ];
}

List<HostServiceBinding> _defaultBindings() => [
  HostServiceBinding(
    pluginId: OfficialPluginIds.storageCore,
    bind: (context, ref) {
      context.provide(kvStoreToken, const DeferredKvStoreService());
    },
  ),
];

class _MemorySessionStore implements LucentSessionStore {
  LucentSessionTokens? tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<LucentSessionTokens?> read() async => tokens;

  @override
  Future<String?> readAccessToken() async => tokens?.accessToken;

  @override
  Future<String?> readRefreshToken() async => tokens?.refreshToken;

  @override
  Future<void> write(LucentSessionTokens tokens) async {
    this.tokens = tokens;
  }
}

class _FakeSyncWorker extends Mock implements SyncWorker {}

class _FakeDioClient extends Mock implements LucentDioClient {}

class _FakeProductEventService extends Mock implements ProductEventService {}

class _FakeLocalAssistant extends Mock implements LocalAssistant {}

class _FakeTodayRepository extends Mock implements TodayRepository {}

class _FakeDailyRecordRepository extends Mock
    implements DailyRecordRepository {}

class _FakeMedicineWorkspaceRepository extends Mock
    implements MedicineWorkspaceRepository {}

class _FakeReviewRepository extends Mock implements ReviewRepository {}

class _FakeReviewDashboardRepository extends Mock
    implements ReviewDashboardRepository {}

class _FakeReviewDigestRepository extends Mock
    implements ReviewDigestRepository {}

class _FakeMineRepository extends Mock implements MineRepository {}

class _FakeNotificationRepository extends Mock
    implements NotificationRepository {}

class _FakeLegalRepository extends Mock implements LegalRepository {}

class _FakeRecordRepository extends Mock implements RecordRepository {}

class _FakeUserSettingsRepository extends Mock
    implements UserSettingsRepository {}

class _FakeLocalNotificationGateway extends Mock
    implements LocalNotificationGateway {}

class _FakeImageCompressionService implements ImageCompressionService {
  @override
  Future<Uint8List> compressForAiRecognition(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) async => bytes;

  @override
  Future<Uint8List> compressForUpload(
    Uint8List bytes, {
    int? maxWidth,
    int? maxHeight,
    int? quality,
  }) async => bytes;
}

class _FakeNetworkFactory implements LucentClientFactory {
  _FakeNetworkFactory(this.client);

  final LucentDioClient client;
  int createCalls = 0;

  @override
  LucentDioClient create({
    required String baseUrl,
    required LucentSessionStore sessionStore,
    required String Function() localeResolver,
    required void Function(String traceId) onTraceId,
  }) {
    createCalls++;
    return client;
  }
}

class _FakeDatabase extends Mock implements AppDatabase {}

class _FakeSafetyRepository extends Mock
    implements MedicineRiskCheckRepository {}

class _FakeMedicineRelationsRepository extends Mock
    implements MedicineRelationsRepository {}

class _FakeLayoutRepository extends Mock implements LayoutRepository {}

class _FakeMedicineSearchRepository extends Mock
    implements MedicineSearchRepository {}

class _FakeHealthContextRepository extends Mock
    implements HealthContextRepository {}

class _FakeReminderRepository extends Mock implements ReminderRepository {}

class _FakeDoseLogRepository extends Mock implements DoseLogRepository {}

class _FakeChannelsRepository extends Mock implements ChannelsRepository {}

class _FakeConnectorsRepository extends Mock implements ConnectorsRepository {}

class _FakeRunnersRepository extends Mock implements RunnersRepository {}

class _FakeSkillsRepository extends Mock implements SkillsRepository {}

class _FakeAssistantRepository extends Mock implements AssistantRepository {}

class _FakeAssistantAttachmentsRepository extends Mock
    implements AssistantAttachmentsRepository {}

class _FakeAssistantModelsRepository extends Mock
    implements AssistantModelsRepository {}

class _FakeAuthGateway implements AuthSessionGateway {
  @override
  TaskEither<LucentFailure, SessionUserSnapshot> fetchAccount() =>
      throw UnimplementedError();

  @override
  TaskEither<LucentFailure, SessionSnapshot> refreshSession({
    required String refreshToken,
  }) => throw UnimplementedError();

  @override
  TaskEither<LucentFailure, void> logout() => throw UnimplementedError();
}

void main() {
  setUp(() => KvTestStore.install());

  test(
    'storage capability is provided by a replaceable plugin service',
    () async {
      final customStore = MemoryKvStore();
      final container = ProviderContainer(
        overrides: _overrides(
          bindings: [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, customStore);
              },
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);

      expect(identical(container.read(kvStoreProvider), customStore), isTrue);
      final store = container.read(pluginSettingsStoreProvider);
      const setting = PluginSettingContribution(
        key: 'mode',
        type: 'select',
        title: {'en-US': 'Mode'},
      );
      await store.write('luminous.demo', setting, 'fast');
      expect(
        customStore.snapshot()['plugin.luminous.demo.settings.mode'],
        'fast',
      );

      final disabled = ProviderContainer(
        overrides: _overrides(
          bindings: [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, customStore);
              },
            ),
          ],
          disabled: {OfficialPluginIds.storageCore},
        ),
      );
      addTearDown(disabled.dispose);
      await disabled.read(pluginsListProvider.future);
      Object? error;
      try {
        disabled.read(kvStoreProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      expect(
        disabled.read(pluginRuntimeSyncProvider).maybeService(kvStoreToken),
        isNull,
      );
    },
  );

  test(
    'default storage binder persists plugin settings and restores on re-enable',
    () async {
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => _defaultBindings(),
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(container.read(kvStoreProvider), isA<DeferredKvStoreService>());

      final store = container.read(pluginSettingsStoreProvider);
      const setting = PluginSettingContribution(
        key: 'flag',
        type: 'boolean',
        title: {'en-US': 'Flag'},
      );
      await store.write('luminous.demo', setting, true);
      expect(
        KvStore.instance.getOrNull<bool>('plugin.luminous.demo.settings.flag'),
        isTrue,
      );

      current = _entries(disabled: {OfficialPluginIds.storageCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      Object? error;
      try {
        container.read(kvStoreProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(container.read(kvStoreProvider), isA<DeferredKvStoreService>());
      expect(
        container
            .read(pluginSettingsStoreProvider)
            .read('luminous.demo', setting),
        isTrue,
      );
    },
  );

  test(
    'auth session store and gateway are plugin services that unload',
    () async {
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final runtime = container.read(pluginRuntimeSyncProvider);
      expect(runtime.providerOf(sessionStoreToken), OfficialPluginIds.authCore);
      expect(runtime.providerOf(authGatewayToken), OfficialPluginIds.authCore);
      expect(
        container.read(lucentSessionStoreProvider),
        same(runtime.service(sessionStoreToken)),
      );
      expect(
        container.read(authSessionGatewayProvider),
        same(runtime.service(authGatewayToken)),
      );

      current = _entries(disabled: {OfficialPluginIds.authCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      final disabledRuntime = container.read(pluginRuntimeSyncProvider);
      expect(disabledRuntime.maybeService(sessionStoreToken), isNull);
      expect(disabledRuntime.maybeService(authGatewayToken), isNull);
      for (final read in <Object Function()>[
        () => container.read(lucentSessionStoreProvider),
        () => container.read(authSessionGatewayProvider),
      ]) {
        Object? error;
        try {
          read();
        } catch (e) {
          error = e;
        }
        expect(error, isNotNull);
      }

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container.read(lucentSessionStoreProvider),
        isA<LucentSessionStore>(),
      );
      expect(
        container.read(authSessionGatewayProvider),
        isA<AuthSessionGateway>(),
      );
    },
  );

  test('auth service providers can be replaced by host bindings', () async {
    final fakeStore = _MemorySessionStore();
    final fakeGateway = _FakeAuthGateway();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, const DeferredKvStoreService());
              },
            ),
            HostServiceBinding(
              pluginId: OfficialPluginIds.authCore,
              bind: (context, ref) {
                context
                  ..provide(sessionStoreToken, fakeStore)
                  ..provide(authGatewayToken, fakeGateway);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(lucentSessionStoreProvider), fakeStore),
      isTrue,
    );
    expect(
      identical(container.read(authSessionGatewayProvider), fakeGateway),
      isTrue,
    );
  });

  test(
    'sync worker is provided by the sync-core plugin and can be replaced',
    () async {
      var current = _entries();
      final fake = _FakeSyncWorker();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.storageCore,
                bind: (context, ref) {
                  context.provide(kvStoreToken, const DeferredKvStoreService());
                },
              ),
              HostServiceBinding(
                pluginId: OfficialPluginIds.syncCore,
                bind: (context, ref) {
                  context.provide(syncWorkerToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(syncWorkerProvider), fake), isTrue);
      expect(
        container.read(pluginRuntimeSyncProvider).providerOf(syncWorkerToken),
        OfficialPluginIds.syncCore,
      );

      current = _entries(disabled: {OfficialPluginIds.syncCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container.read(pluginRuntimeSyncProvider).maybeService(syncWorkerToken),
        isNull,
      );
      Object? error;
      try {
        container.read(syncWorkerProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(syncWorkerProvider), fake), isTrue);
    },
  );

  test(
    'default binders register sync worker lazily without resolving it',
    () async {
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final runtime = container.read(pluginRuntimeSyncProvider);
      expect(runtime.providerOf(syncWorkerToken), OfficialPluginIds.syncCore);
    },
  );

  test('safety risk repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeSafetyRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, const DeferredKvStoreService());
              },
            ),
            HostServiceBinding(
              pluginId: OfficialPluginIds.safetyCore,
              bind: (context, ref) {
                context.provide(safetyRiskRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(medicineRiskCheckRepositoryProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(safetyRiskRepositoryToken),
      OfficialPluginIds.safetyCore,
    );

    current = _entries(disabled: {OfficialPluginIds.safetyCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(safetyRiskRepositoryToken),
      isNull,
    );
    Object? error;
    try {
      container.read(medicineRiskCheckRepositoryProvider);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(medicineRiskCheckRepositoryProvider), fake),
      isTrue,
    );
  });

  test('default binders register safety repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(safetyRiskRepositoryToken),
      OfficialPluginIds.safetyCore,
    );
  });

  test(
    'assistant and model repositories are replaceable plugin services',
    () async {
      var current = _entries();
      final assistant = _FakeAssistantRepository();
      final attachments = _FakeAssistantAttachmentsRepository();
      final models = _FakeAssistantModelsRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.assistantCore,
                bind: (context, ref) {
                  context
                    ..provide(assistantRepositoryToken, assistant)
                    ..provide(assistantAttachmentsRepositoryToken, attachments);
                },
              ),
              HostServiceBinding(
                pluginId: OfficialPluginIds.modelsCore,
                bind: (context, ref) {
                  context.provide(assistantModelsRepositoryToken, models);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(assistantRepositoryProvider), assistant),
        isTrue,
      );
      expect(
        identical(
          container.read(assistantAttachmentsRepositoryProvider),
          attachments,
        ),
        isTrue,
      );
      expect(
        identical(container.read(assistantModelsRepositoryProvider), models),
        isTrue,
      );

      current = _entries(disabled: {OfficialPluginIds.assistantCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      for (final read in <Object Function()>[
        () => container.read(assistantRepositoryProvider),
        () => container.read(assistantAttachmentsRepositoryProvider),
      ]) {
        Object? error;
        try {
          read();
        } catch (e) {
          error = e;
        }
        expect(error, isNotNull);
      }
      expect(
        identical(container.read(assistantModelsRepositoryProvider), models),
        isTrue,
      );

      current = _entries(disabled: {OfficialPluginIds.modelsCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      Object? modelsError;
      try {
        container.read(assistantModelsRepositoryProvider);
      } catch (e) {
        modelsError = e;
      }
      expect(modelsError, isNotNull);
      expect(
        identical(container.read(assistantRepositoryProvider), assistant),
        isTrue,
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(assistantRepositoryProvider), assistant),
        isTrue,
      );
      expect(
        identical(container.read(assistantModelsRepositoryProvider), models),
        isTrue,
      );
    },
  );

  test(
    'default binders register assistant and model services lazily',
    () async {
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final runtime = container.read(pluginRuntimeSyncProvider);
      expect(
        runtime.providerOf(assistantRepositoryToken),
        OfficialPluginIds.assistantCore,
      );
      expect(
        runtime.providerOf(assistantAttachmentsRepositoryToken),
        OfficialPluginIds.assistantCore,
      );
      expect(
        runtime.providerOf(assistantModelsRepositoryToken),
        OfficialPluginIds.modelsCore,
      );
    },
  );

  test('database is a replaceable storage-core plugin service', () async {
    var current = _entries();
    final fakeDatabase = _FakeDatabase();
    final customStore = MemoryKvStore();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context
                  ..provide(kvStoreToken, customStore)
                  ..provide(databaseToken, fakeDatabase);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(appDatabaseProvider), fakeDatabase),
      isTrue,
    );
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(databaseToken),
      OfficialPluginIds.storageCore,
    );

    current = _entries(disabled: {OfficialPluginIds.storageCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).maybeService(databaseToken),
      isNull,
    );
    for (final read in <Object Function()>[
      () => container.read(appDatabaseProvider),
      () => container.read(kvStoreProvider),
    ]) {
      Object? error;
      try {
        read();
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
    }

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(appDatabaseProvider), fakeDatabase),
      isTrue,
    );
  });

  test('default binders register database lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(databaseToken),
      OfficialPluginIds.storageCore,
    );
  });

  test('network client factory is a replaceable plugin service', () async {
    var current = _entries();
    final fakeClient = _FakeDioClient();
    final factory = _FakeNetworkFactory(fakeClient);
    final fakeSessionStore = _MemorySessionStore();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.storageCore,
              bind: (context, ref) {
                context.provide(kvStoreToken, const DeferredKvStoreService());
              },
            ),
            HostServiceBinding(
              pluginId: OfficialPluginIds.authCore,
              bind: (context, ref) {
                context
                  ..provide(sessionStoreToken, fakeSessionStore)
                  ..provide(authGatewayToken, _FakeAuthGateway());
              },
            ),
            HostServiceBinding(
              pluginId: OfficialPluginIds.networkCore,
              bind: (context, ref) {
                context.provide(networkClientFactoryToken, factory);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(lucentDioClientProvider), fakeClient),
      isTrue,
    );
    expect(factory.createCalls, 1);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(networkClientFactoryToken),
      OfficialPluginIds.networkCore,
    );

    current = _entries(disabled: {OfficialPluginIds.networkCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(networkClientFactoryToken),
      isNull,
    );
    Object? error;
    try {
      container.read(lucentDioClientProvider);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(lucentDioClientProvider), fakeClient),
      isTrue,
    );
    expect(factory.createCalls, 2);
  });

  test('default binders register network client factory lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(networkClientFactoryToken),
      OfficialPluginIds.networkCore,
    );
  });

  test(
    'preference controllers read and persist through storage plugin service',
    () async {
      final store = MemoryKvStore();
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.storageCore,
                bind: (context, ref) {
                  context.provide(kvStoreToken, store);
                },
              ),
              HostServiceBinding(
                pluginId: OfficialPluginIds.shellCore,
                bind: (context, ref) {
                  context.provide(talkerToken, createHostTalker());
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      await container.read(themeControllerProvider.future);
      await container.read(localeControllerProvider.future);
      await container.read(accessibilitySettingsControllerProvider.future);
      await container.read(featureFlagsControllerProvider.future);
      await container.read(developerSettingsControllerProvider.future);

      await container
          .read(themeControllerProvider.notifier)
          .setMode(AppThemeModePreference.dark);
      await container
          .read(localeControllerProvider.notifier)
          .setLocale(AppLocale.en);
      await container
          .read(accessibilitySettingsControllerProvider.notifier)
          .setHighContrast(true);
      await container
          .read(featureFlagsControllerProvider.notifier)
          .setGenUiEnabled(true);
      expect(store.getOrNull<String>(PrefKeys.themeMode), 'dark');
      expect(store.getOrNull<String>(PrefKeys.appLocale), 'en');
      expect(store.getOrNull<bool>(PrefKeys.accessibilityHighContrast), isTrue);
      expect(store.getOrNull<bool>(PrefKeys.featureFlagsGenUiEnabled), isTrue);

      current = _entries(disabled: {OfficialPluginIds.storageCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      Object? error;
      try {
        container.read(kvStoreServiceProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      Object? themeError;
      try {
        await container.read(themeControllerProvider.future);
      } catch (e) {
        themeError = e;
      }
      expect(themeError, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      final restored = await container.read(themeControllerProvider.future);
      expect(restored.mode, AppThemeModePreference.dark);
    },
  );

  test('product event analytics is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeProductEventService();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.analyticsCore,
              bind: (context, ref) {
                context.provide(productEventServiceToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(productEventServiceProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(productEventServiceToken),
      OfficialPluginIds.analyticsCore,
    );

    current = _entries(disabled: {OfficialPluginIds.analyticsCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(productEventServiceToken),
      isNull,
    );
    Object? error;
    try {
      container.read(productEventServiceProvider);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(productEventServiceProvider), fake),
      isTrue,
    );
  });

  test('default binders register analytics product events lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(productEventServiceToken),
      OfficialPluginIds.analyticsCore,
    );
  });

  test(
    'local assistant runtime is a replaceable model plugin service',
    () async {
      var current = _entries();
      final fake = _FakeLocalAssistant();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.modelsCore,
                bind: (context, ref) {
                  context.provide(localAssistantToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(localAssistantProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(localAssistantToken),
        OfficialPluginIds.modelsCore,
      );

      current = _entries(disabled: {OfficialPluginIds.modelsCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(localAssistantToken),
        isNull,
      );
      Object? error;
      try {
        container.read(localAssistantProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(localAssistantProvider), fake), isTrue);
    },
  );

  test('default binders register local assistant lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(localAssistantToken),
      OfficialPluginIds.modelsCore,
    );
  });

  test('host logger is a replaceable shell-core plugin service', () async {
    var current = _entries();
    final fake = talker_pkg.Talker();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.shellCore,
              bind: (context, ref) {
                context.provide(talkerToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(talkerProvider), fake), isTrue);
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(talkerToken),
      OfficialPluginIds.shellCore,
    );

    current = _entries(disabled: {OfficialPluginIds.shellCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).maybeService(talkerToken),
      isNull,
    );
    Object? error;
    try {
      container.read(talkerProvider);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(talkerProvider), fake), isTrue);
  });

  test('default binders register host logger in shell-core', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(talkerToken),
      OfficialPluginIds.shellCore,
    );
    expect(
      identical(
        container.read(talkerProvider),
        container.read(pluginRuntimeSyncProvider).service(talkerToken),
      ),
      isTrue,
    );
  });

  test('local notification gateway is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeLocalNotificationGateway();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.notificationCore,
              bind: (context, ref) {
                context.provide(localNotificationGatewayToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(localNotificationGatewayProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(localNotificationGatewayToken),
      OfficialPluginIds.notificationCore,
    );

    current = _entries(disabled: {OfficialPluginIds.notificationCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(localNotificationGatewayToken),
      isNull,
    );
    Object? error;
    try {
      container.read(localNotificationGatewayProvider);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(localNotificationGatewayProvider), fake),
      isTrue,
    );
  });

  test(
    'default notification binder disposes the gateway when unloaded',
    () async {
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final gateway = container.read(localNotificationGatewayProvider);
      expect(gateway, isA<LocalNotificationGateway>());
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(localNotificationGatewayToken),
        OfficialPluginIds.notificationCore,
      );
      final closed = Completer<void>();
      final subscription = gateway.tapEvents.listen(
        (_) {},
        onDone: closed.complete,
      );
      addTearDown(subscription.cancel);

      current = _entries(disabled: {OfficialPluginIds.notificationCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(localNotificationGatewayToken),
        isNull,
      );
      await closed.future;

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container.read(localNotificationGatewayProvider),
        isA<LocalNotificationGateway>(),
      );
    },
  );

  test(
    'image compression is a replaceable storage-core plugin service',
    () async {
      var current = _entries();
      final fake = _FakeImageCompressionService();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.storageCore,
                bind: (context, ref) {
                  context
                    ..provide(kvStoreToken, const DeferredKvStoreService())
                    ..provide(imageCompressionToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(imageCompressionProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(imageCompressionToken),
        OfficialPluginIds.storageCore,
      );

      current = _entries(disabled: {OfficialPluginIds.storageCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(imageCompressionToken),
        isNull,
      );
      Object? error;
      try {
        container.read(imageCompressionProvider);
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(imageCompressionProvider), fake), isTrue);
    },
  );

  test('default binders register image compression in storage-core', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(imageCompressionToken),
      OfficialPluginIds.storageCore,
    );
    expect(
      container.read(imageCompressionProvider),
      isA<HostImageCompressionService>(),
    );
  });

  test(
    'default auth session store receives the storage plugin fallback',
    () async {
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final store = container.read(lucentSessionStoreProvider);
      expect(store, isA<SecureLucentSessionStore>());
      expect(
        (store as SecureLucentSessionStore).fallbackStore,
        isA<KvStoreLucentSessionStore>(),
      );
    },
  );

  test(
    'today dashboard repository is a replaceable today-core service',
    () async {
      var current = _entries();
      final fake = _FakeTodayRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.todayCore,
                bind: (context, ref) {
                  context.provide(todayRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(todayRepositoryProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(todayRepositoryToken),
        OfficialPluginIds.todayCore,
      );

      current = _entries(disabled: {OfficialPluginIds.todayCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(todayRepositoryToken),
        isNull,
      );
      expect(() => container.read(todayRepositoryProvider), throwsA(anything));

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(todayRepositoryProvider), fake), isTrue);
    },
  );

  test('default binders register today repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(todayRepositoryToken),
      OfficialPluginIds.todayCore,
    );
  });

  test(
    'daily record repository is a replaceable record-core service',
    () async {
      var current = _entries();
      final fake = _FakeDailyRecordRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.recordCore,
                bind: (context, ref) {
                  context.provide(recordDailyRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(dailyRecordRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(recordDailyRepositoryToken),
        OfficialPluginIds.recordCore,
      );

      current = _entries(disabled: {OfficialPluginIds.recordCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(recordDailyRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(dailyRecordRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(dailyRecordRepositoryProvider), fake),
        isTrue,
      );
    },
  );

  test('default binders register record repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(recordDailyRepositoryToken),
      OfficialPluginIds.recordCore,
    );
  });

  test(
    'medicine workspace repository is a replaceable medicine-core service',
    () async {
      var current = _entries();
      final fake = _FakeMedicineWorkspaceRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.medicineCore,
                bind: (context, ref) {
                  context.provide(medicineWorkspaceRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(medicineWorkspaceRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(medicineWorkspaceRepositoryToken),
        OfficialPluginIds.medicineCore,
      );

      current = _entries(disabled: {OfficialPluginIds.medicineCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(medicineWorkspaceRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(medicineWorkspaceRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(medicineWorkspaceRepositoryProvider), fake),
        isTrue,
      );
    },
  );

  test(
    'default binders register medicine workspace repository lazily',
    () async {
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(medicineWorkspaceRepositoryToken),
        OfficialPluginIds.medicineCore,
      );
    },
  );

  test(
    'review repositories are replaceable review-core plugin services',
    () async {
      var current = _entries();
      final repository = _FakeReviewRepository();
      final dashboard = _FakeReviewDashboardRepository();
      final digest = _FakeReviewDigestRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.reviewCore,
                bind: (context, ref) {
                  context
                    ..provide(reviewRepositoryToken, repository)
                    ..provide(reviewDashboardRepositoryToken, dashboard)
                    ..provide(reviewDigestRepositoryToken, digest);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(reviewRepositoryProvider), repository),
        isTrue,
      );
      expect(
        identical(container.read(reviewDashboardRepositoryProvider), dashboard),
        isTrue,
      );
      expect(
        identical(container.read(reviewDigestRepositoryProvider), digest),
        isTrue,
      );
      final runtime = container.read(pluginRuntimeSyncProvider);
      expect(
        runtime.providerOf(reviewRepositoryToken),
        OfficialPluginIds.reviewCore,
      );
      expect(
        runtime.providerOf(reviewDashboardRepositoryToken),
        OfficialPluginIds.reviewCore,
      );
      expect(
        runtime.providerOf(reviewDigestRepositoryToken),
        OfficialPluginIds.reviewCore,
      );

      current = _entries(disabled: {OfficialPluginIds.reviewCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      final disabled = container.read(pluginRuntimeSyncProvider);
      expect(disabled.maybeService(reviewRepositoryToken), isNull);
      expect(disabled.maybeService(reviewDashboardRepositoryToken), isNull);
      expect(disabled.maybeService(reviewDigestRepositoryToken), isNull);
      expect(() => container.read(reviewRepositoryProvider), throwsA(anything));
      expect(
        () => container.read(reviewDashboardRepositoryProvider),
        throwsA(anything),
      );
      expect(
        () => container.read(reviewDigestRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(reviewRepositoryProvider), repository),
        isTrue,
      );
      expect(
        identical(container.read(reviewDashboardRepositoryProvider), dashboard),
        isTrue,
      );
      expect(
        identical(container.read(reviewDigestRepositoryProvider), digest),
        isTrue,
      );
    },
  );

  test('default binders register review repositories lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    final runtime = container.read(pluginRuntimeSyncProvider);
    expect(
      runtime.providerOf(reviewRepositoryToken),
      OfficialPluginIds.reviewCore,
    );
    expect(
      runtime.providerOf(reviewDashboardRepositoryToken),
      OfficialPluginIds.reviewCore,
    );
    expect(
      runtime.providerOf(reviewDigestRepositoryToken),
      OfficialPluginIds.reviewCore,
    );
  });

  test(
    'mine dashboard repository is a replaceable mine-core service',
    () async {
      var current = _entries();
      final fake = _FakeMineRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.mineCore,
                bind: (context, ref) {
                  context.provide(mineRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(mineRepositoryProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(mineRepositoryToken),
        OfficialPluginIds.mineCore,
      );

      current = _entries(disabled: {OfficialPluginIds.mineCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(mineRepositoryToken),
        isNull,
      );
      expect(() => container.read(mineRepositoryProvider), throwsA(anything));

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(mineRepositoryProvider), fake), isTrue);
    },
  );

  test('default binders register mine repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container.read(pluginRuntimeSyncProvider).providerOf(mineRepositoryToken),
      OfficialPluginIds.mineCore,
    );
  });

  test(
    'notification inbox repository is a replaceable plugin service',
    () async {
      var current = _entries();
      final fake = _FakeNotificationRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.notificationCore,
                bind: (context, ref) {
                  context.provide(notificationRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(notificationRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(notificationRepositoryToken),
        OfficialPluginIds.notificationCore,
      );

      current = _entries(disabled: {OfficialPluginIds.notificationCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(notificationRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(notificationRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(notificationRepositoryProvider), fake),
        isTrue,
      );
    },
  );

  test('default binders register notification repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(notificationRepositoryToken),
      OfficialPluginIds.notificationCore,
    );
  });

  test(
    'legal documents repository is a replaceable legal-core service',
    () async {
      var current = _entries();
      final fake = _FakeLegalRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.legalCore,
                bind: (context, ref) {
                  context.provide(legalRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(legalRepositoryProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(legalRepositoryToken),
        OfficialPluginIds.legalCore,
      );

      current = _entries(disabled: {OfficialPluginIds.legalCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(legalRepositoryToken),
        isNull,
      );
      expect(() => container.read(legalRepositoryProvider), throwsA(anything));

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(legalRepositoryProvider), fake), isTrue);
    },
  );

  test('default binders register legal repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(legalRepositoryToken),
      OfficialPluginIds.legalCore,
    );
  });

  test(
    'record dashboard repository is a replaceable record-core service',
    () async {
      var current = _entries();
      final fake = _FakeRecordRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.recordCore,
                bind: (context, ref) {
                  context.provide(recordRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(recordRepositoryProvider), fake), isTrue);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(recordRepositoryToken),
        OfficialPluginIds.recordCore,
      );

      current = _entries(disabled: {OfficialPluginIds.recordCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(recordRepositoryToken),
        isNull,
      );
      expect(() => container.read(recordRepositoryProvider), throwsA(anything));

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(identical(container.read(recordRepositoryProvider), fake), isTrue);
    },
  );

  test('default binders register record dashboard repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(recordRepositoryToken),
      OfficialPluginIds.recordCore,
    );
  });

  test(
    'user settings repository is a replaceable settings-core service',
    () async {
      var current = _entries();
      final fake = _FakeUserSettingsRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.settingsCore,
                bind: (context, ref) {
                  context.provide(userSettingsRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(userSettingsRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(userSettingsRepositoryToken),
        OfficialPluginIds.settingsCore,
      );

      current = _entries(disabled: {OfficialPluginIds.settingsCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(userSettingsRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(userSettingsRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(userSettingsRepositoryProvider), fake),
        isTrue,
      );
    },
  );

  test('default binders register user settings repository lazily', () async {
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(userSettingsRepositoryToken),
      OfficialPluginIds.settingsCore,
    );
  });

  test(
    'executable plugin loader is a fail-closed plugins-core service',
    () async {
      var current = _entries();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(executablePluginLoaderToken),
        OfficialPluginIds.pluginsCore,
      );
      final loader = container.read(resolvedExecutablePluginLoaderProvider);
      expect(loader, isA<JsExecutablePluginLoader>());
      final webRejected = await JsExecutablePluginLoader(web: true).load(
        ExecutablePluginPackageRequest(
          pluginId: 'acme.demo',
          runtime: ExecutablePluginRuntime.javascript,
          moduleBytes: executablePluginSourceBytes(
            'globalThis.lumenPlugin = {};',
          ),
        ),
      );
      expect(webRejected, isA<ExecutablePluginLoadRejected>());

      current = _entries(disabled: {OfficialPluginIds.pluginsCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(executablePluginLoaderToken),
        isNull,
      );
      expect(
        () => container.read(resolvedExecutablePluginLoaderProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(executablePluginLoaderToken),
        OfficialPluginIds.pluginsCore,
      );
    },
  );

  test(
    'medicine relations repository is a replaceable safety-core service',
    () async {
      var current = _entries();
      final fake = _FakeMedicineRelationsRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.safetyCore,
                bind: (context, ref) {
                  context.provide(medicineRelationsRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(medicineRelationsRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(medicineRelationsRepositoryToken),
        OfficialPluginIds.safetyCore,
      );

      current = _entries(disabled: {OfficialPluginIds.safetyCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(medicineRelationsRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(medicineRelationsRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(medicineRelationsRepositoryProvider), fake),
        isTrue,
      );
    },
  );

  test(
    'default binders register medicine relations repository lazily',
    () async {
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(medicineRelationsRepositoryToken),
        OfficialPluginIds.safetyCore,
      );
    },
  );

  test('connectors repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeConnectorsRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.connectorsCore,
              bind: (context, ref) {
                context.provide(connectorsRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(connectorsRepositoryProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(connectorsRepositoryToken),
      OfficialPluginIds.connectorsCore,
    );

    current = _entries(disabled: {OfficialPluginIds.connectorsCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(connectorsRepositoryToken),
      isNull,
    );
    expect(
      () => container.read(connectorsRepositoryProvider),
      throwsA(anything),
    );

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(connectorsRepositoryProvider), fake),
      isTrue,
    );

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(connectorsRepositoryToken),
      OfficialPluginIds.connectorsCore,
    );
  });

  test('skills repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeSkillsRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.skillsCore,
              bind: (context, ref) {
                context.provide(skillsRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(skillsRepositoryProvider), fake), isTrue);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(skillsRepositoryToken),
      OfficialPluginIds.skillsCore,
    );

    current = _entries(disabled: {OfficialPluginIds.skillsCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(skillsRepositoryToken),
      isNull,
    );
    expect(() => container.read(skillsRepositoryProvider), throwsA(anything));

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(skillsRepositoryProvider), fake), isTrue);

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(skillsRepositoryToken),
      OfficialPluginIds.skillsCore,
    );
  });

  test('runners repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeRunnersRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.runnersCore,
              bind: (context, ref) {
                context.provide(runnersRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(runnersRepositoryProvider), fake), isTrue);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(runnersRepositoryToken),
      OfficialPluginIds.runnersCore,
    );

    current = _entries(disabled: {OfficialPluginIds.runnersCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(runnersRepositoryToken),
      isNull,
    );
    expect(() => container.read(runnersRepositoryProvider), throwsA(anything));

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(runnersRepositoryProvider), fake), isTrue);

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(runnersRepositoryToken),
      OfficialPluginIds.runnersCore,
    );
  });

  test('channels repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeChannelsRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.channelsCore,
              bind: (context, ref) {
                context.provide(channelsRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(channelsRepositoryProvider), fake), isTrue);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(channelsRepositoryToken),
      OfficialPluginIds.channelsCore,
    );

    current = _entries(disabled: {OfficialPluginIds.channelsCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(channelsRepositoryToken),
      isNull,
    );
    expect(() => container.read(channelsRepositoryProvider), throwsA(anything));

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(channelsRepositoryProvider), fake), isTrue);

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(channelsRepositoryToken),
      OfficialPluginIds.channelsCore,
    );
  });

  test('health context repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeHealthContextRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.healthDataCore,
              bind: (context, ref) {
                context.provide(healthContextRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(healthContextRepositoryProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(healthContextRepositoryToken),
      OfficialPluginIds.healthDataCore,
    );

    current = _entries(disabled: {OfficialPluginIds.healthDataCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(healthContextRepositoryToken),
      isNull,
    );
    expect(
      () => container.read(healthContextRepositoryProvider),
      throwsA(anything),
    );

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(healthContextRepositoryProvider), fake),
      isTrue,
    );

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(healthContextRepositoryToken),
      OfficialPluginIds.healthDataCore,
    );
  });

  test(
    'medicine reminder repository is a replaceable plugin service',
    () async {
      var current = _entries();
      final fake = _FakeReminderRepository();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          hostPluginServiceBindersProvider.overrideWith(
            (ref) => [
              HostServiceBinding(
                pluginId: OfficialPluginIds.medicineCore,
                bind: (context, ref) {
                  context.provide(reminderRepositoryToken, fake);
                },
              ),
            ],
          ),
          pluginsListProvider.overrideWith((ref) async => current),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(reminderRepositoryProvider), fake),
        isTrue,
      );
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .providerOf(reminderRepositoryToken),
        OfficialPluginIds.medicineCore,
      );

      current = _entries(disabled: {OfficialPluginIds.medicineCore});
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        container
            .read(pluginRuntimeSyncProvider)
            .maybeService(reminderRepositoryToken),
        isNull,
      );
      expect(
        () => container.read(reminderRepositoryProvider),
        throwsA(anything),
      );

      current = _entries();
      container.invalidate(pluginsListProvider);
      await container.read(pluginsListProvider.future);
      expect(
        identical(container.read(reminderRepositoryProvider), fake),
        isTrue,
      );

      final defaultContainer = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(defaultContainer.dispose);
      await defaultContainer.read(pluginsListProvider.future);
      expect(
        defaultContainer
            .read(pluginRuntimeSyncProvider)
            .providerOf(reminderRepositoryToken),
        OfficialPluginIds.medicineCore,
      );
    },
  );

  test('dose log repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeDoseLogRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.medicineCore,
              bind: (context, ref) {
                context.provide(doseLogRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(doseLogRepositoryProvider), fake), isTrue);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(doseLogRepositoryToken),
      OfficialPluginIds.medicineCore,
    );

    current = _entries(disabled: {OfficialPluginIds.medicineCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(doseLogRepositoryToken),
      isNull,
    );
    expect(() => container.read(doseLogRepositoryProvider), throwsA(anything));

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(doseLogRepositoryProvider), fake), isTrue);

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(doseLogRepositoryToken),
      OfficialPluginIds.medicineCore,
    );
  });

  test('layout repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeLayoutRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.customizerCore,
              bind: (context, ref) {
                context.provide(layoutRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(layoutRepositoryProvider), fake), isTrue);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(layoutRepositoryToken),
      OfficialPluginIds.customizerCore,
    );

    current = _entries(disabled: {OfficialPluginIds.customizerCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(layoutRepositoryToken),
      isNull,
    );
    expect(() => container.read(layoutRepositoryProvider), throwsA(anything));

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(identical(container.read(layoutRepositoryProvider), fake), isTrue);

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(layoutRepositoryToken),
      OfficialPluginIds.customizerCore,
    );
  });

  test('medicine search repository is a replaceable plugin service', () async {
    var current = _entries();
    final fake = _FakeMedicineSearchRepository();
    final container = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        hostPluginServiceBindersProvider.overrideWith(
          (ref) => [
            HostServiceBinding(
              pluginId: OfficialPluginIds.searchCore,
              bind: (context, ref) {
                context.provide(searchRepositoryToken, fake);
              },
            ),
          ],
        ),
        pluginsListProvider.overrideWith((ref) async => current),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(medicineSearchRepositoryProvider), fake),
      isTrue,
    );
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .providerOf(searchRepositoryToken),
      OfficialPluginIds.searchCore,
    );

    current = _entries(disabled: {OfficialPluginIds.searchCore});
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      container
          .read(pluginRuntimeSyncProvider)
          .maybeService(searchRepositoryToken),
      isNull,
    );
    expect(
      () => container.read(medicineSearchRepositoryProvider),
      throwsA(anything),
    );

    current = _entries();
    container.invalidate(pluginsListProvider);
    await container.read(pluginsListProvider.future);
    expect(
      identical(container.read(medicineSearchRepositoryProvider), fake),
      isTrue,
    );

    final defaultContainer = ProviderContainer(
      overrides: [
        ...compositionProviderOverrides(),
        ...pluginServiceProviderOverrides(),
        pluginsListProvider.overrideWith((ref) async => _entries()),
      ],
    );
    addTearDown(defaultContainer.dispose);
    await defaultContainer.read(pluginsListProvider.future);
    expect(
      defaultContainer
          .read(pluginRuntimeSyncProvider)
          .providerOf(searchRepositoryToken),
      OfficialPluginIds.searchCore,
    );
  });

  test(
    'host capabilities are permission-gated and scope storage keys',
    () async {
      final store = MemoryKvStore();
      final container = ProviderContainer(
        overrides: [
          ...compositionProviderOverrides(),
          ...pluginServiceProviderOverrides(),
          kvStoreProvider.overrideWithValue(store),
          pluginsListProvider.overrideWith((ref) async => _entries()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(pluginsListProvider.future);
      final capabilities = container.read(pluginHostCapabilitiesProvider);
      expect(
        capabilities.map((capability) => capability.id),
        containsAll(<String>['storage.kv', 'core.logger']),
      );
      final storage = capabilities.firstWhere(
        (capability) => capability.id == 'storage.kv',
      );
      const granted = [
        PluginPermission(
          scope: 'plugin.capability',
          resources: ['storage.kv'],
          reason: 'storage',
        ),
      ];
      expect(storage.isGrantedBy(granted), isTrue);
      expect(storage.isGrantedBy(const []), isFalse);
      expect(
        await storage.handler('acme.demo', 'get', '{"key":"draft"}'),
        '{"value":null}',
      );
      expect(
        await storage.handler(
          'acme.demo',
          'set',
          '{"key":"draft","value":"saved"}',
        ),
        '{"ok":true}',
      );
      expect(store.getOrNull<String>('plugin.acme.demo.exec.draft'), 'saved');
      expect(
        await storage.handler('acme.demo', 'get', '{"key":"draft"}'),
        '{"value":"saved"}',
      );
      await expectLater(
        storage.handler('acme.demo', 'get', '{"key":"../escape"}'),
        throwsA(isA<FormatException>()),
      );
    },
  );
}
