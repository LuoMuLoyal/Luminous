import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart' show MedicineRemindersApi;
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/medicine/workspace.dart';
import 'package:luminous/app/composition/settings/notification_permission.dart';
import 'package:luminous/app/composition/settings/notification_preferences.dart';
import 'package:luminous/core/i18n/locale.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/notifications/local_notification_gateway.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/reminder/data/datasources/local_preferences.dart';
import 'package:luminous/features/reminder/data/datasources/remote.dart';
import 'package:luminous/features/reminder/domain/entities/sound.dart';
import 'package:luminous/features/reminder/domain/services/notification_planner.dart';
import 'package:luminous/features/reminder/presentation/providers/notification_coordinator.dart';
import 'package:luminous/features/reminder/presentation/providers/reminders.dart';
import 'package:luminous/features/settings/data/datasources/notification_permission.dart';
import 'package:luminous/features/settings/domain/entities/notification_permission_state.dart';
import 'package:luminous/features/settings/domain/entities/notification_preferences.dart';
import 'package:luminous/features/settings/domain/repositories/notification_preferences.dart';
import 'package:luminous/features/settings/presentation/providers/notification/notification.dart';
import 'package:luminous/shared/domain/failure.dart';

import '../helpers/kv_test_store.dart';

void main() {
  const texts = MedicineReminderNotificationTexts(
    defaultTitle: 'Medication reminder',
    defaultBody: 'It is time to take your medicine.',
    channelName: 'Medication reminders',
    channelDescription: 'On-device reminders for your schedule.',
  );

  test(
    'coordinator cancels old ids schedules new ones and persists them',
    () async {
      KvTestStore.install(
        seed: <String, Object>{
          PrefKeys.medicineReminderScheduledNotificationIds: <String>['7', '8'],
        },
      );
      final gateway = _FakeLocalNotificationGateway();
      final coordinator = MedicineReminderNotificationCoordinator(
        gateway: gateway,
        planner: const MedicineReminderNotificationPlanner(),
        preferences: MedicineReminderLocalPreferences(KvStore.instance),
      );

      await coordinator.resync(
        reminders: <MedicineReminderItem>[
          _reminder(id: 'reminder-1', hour: 10),
          _reminder(id: 'reminder-2', hour: 21),
        ],
        remindersEnabled: true,
        sound: MedicineReminderSoundPreference.defaultTone,
        texts: texts,
        now: now,
      );

      expect(gateway.cancelledIds, <int>[7, 8]);
      expect(gateway.scheduledCalls, hasLength(14));

      final preferences = KvStore.instance;
      expect(
        preferences.getOrNull<List<String>>(
          PrefKeys.medicineReminderScheduledNotificationIds,
        ),
        hasLength(14),
      );
    },
  );

  test(
    'coordinator leaves preferences untouched when gateway is unavailable',
    () async {
      KvTestStore.install(
        seed: <String, Object>{
          PrefKeys.medicineReminderScheduledNotificationIds: <String>['7'],
        },
      );
      final gateway = _FakeLocalNotificationGateway(available: false);
      final coordinator = MedicineReminderNotificationCoordinator(
        gateway: gateway,
        planner: const MedicineReminderNotificationPlanner(),
        preferences: MedicineReminderLocalPreferences(KvStore.instance),
      );

      await coordinator.resync(
        reminders: <MedicineReminderItem>[
          _reminder(id: 'reminder-1', hour: 10),
        ],
        remindersEnabled: true,
        sound: MedicineReminderSoundPreference.defaultTone,
        texts: texts,
        now: now,
      );

      expect(gateway.cancelledIds, isEmpty);
      expect(gateway.scheduledCalls, isEmpty);

      final preferences = KvStore.instance;
      expect(
        preferences.getOrNull<List<String>>(
          PrefKeys.medicineReminderScheduledNotificationIds,
        ),
        <String>['7'],
      );
    },
  );

  test('coordinator clears stored ids when reminders are disabled', () async {
    KvTestStore.install(
      seed: <String, Object>{
        PrefKeys.medicineReminderScheduledNotificationIds: <String>['5', '6'],
      },
    );
    final gateway = _FakeLocalNotificationGateway();
    final coordinator = MedicineReminderNotificationCoordinator(
      gateway: gateway,
      planner: const MedicineReminderNotificationPlanner(),
      preferences: MedicineReminderLocalPreferences(KvStore.instance),
    );

    await coordinator.resync(
      reminders: const <MedicineReminderItem>[],
      remindersEnabled: false,
      sound: MedicineReminderSoundPreference.defaultTone,
      texts: texts,
      now: now,
    );

    expect(gateway.cancelledIds, <int>[5, 6]);
    expect(gateway.scheduledCalls, isEmpty);

    final preferences = KvStore.instance;
    expect(
      preferences.getOrNull<List<String>>(
        PrefKeys.medicineReminderScheduledNotificationIds,
      ),
      isEmpty,
    );
  });

  test(
    'sync provider schedules on first run and reschedules after list invalidation',
    () async {
      KvTestStore.install(seed: const <String, Object>{});
      final gateway = _FakeLocalNotificationGateway();
      final reminderSource = _FakeReminderSource([
        _reminder(id: 'reminder-1', hour: 10),
      ]);
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          notificationPreferencesRepositoryProvider.overrideWithValue(
            _FakeNotificationPreferencesRepository(),
          ),
          localeControllerProvider.overrideWith(
            () => _StaticLocaleController(),
          ),
          localNotificationGatewayProvider.overrideWithValue(gateway),
          medicineReminderNotificationNowProvider.overrideWithValue(() => now),
          medicineReminderRemoteDataSourceProvider.overrideWithValue(
            reminderSource,
          ),
          notificationPermissionServiceProvider.overrideWithValue(
            _FakeNotificationPermissionService(
              state: NotificationPermissionState.granted,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);
      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(gateway.scheduledCalls, hasLength(7));
      final firstIds = gateway.scheduledCalls.map((item) => item.id).toList();

      reminderSource.items = <MedicineReminderItem>[
        _reminder(id: 'reminder-1', hour: 11),
      ];
      gateway.cancelledIds.clear();
      gateway.scheduledCalls.clear();
      container.invalidate(medicineReminderListProvider);

      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(gateway.cancelledIds, firstIds);
      expect(gateway.scheduledCalls, hasLength(7));
      expect(
        gateway.scheduledCalls.first.scheduledAt,
        DateTime(2026, 6, 10, 11),
      );
    },
  );

  test(
    'sync provider keeps previous schedule when reminder fetch fails',
    () async {
      KvTestStore.install(
        seed: <String, Object>{
          PrefKeys.medicineReminderScheduledNotificationIds: <String>[
            '11',
            '12',
          ],
        },
      );
      final gateway = _FakeLocalNotificationGateway();
      final reminderSource = _FakeReminderSource(const <MedicineReminderItem>[])
        ..throwOnFetch = true;
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          notificationPreferencesRepositoryProvider.overrideWithValue(
            _FakeNotificationPreferencesRepository(),
          ),
          localeControllerProvider.overrideWith(
            () => _StaticLocaleController(),
          ),
          localNotificationGatewayProvider.overrideWithValue(gateway),
          medicineReminderNotificationNowProvider.overrideWithValue(() => now),
          medicineReminderRemoteDataSourceProvider.overrideWithValue(
            reminderSource,
          ),
          notificationPermissionServiceProvider.overrideWithValue(
            _FakeNotificationPermissionService(
              state: NotificationPermissionState.granted,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);
      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(gateway.cancelledIds, isEmpty);
      expect(gateway.scheduledCalls, isEmpty);

      final preferences = KvStore.instance;
      expect(
        preferences.getOrNull<List<String>>(
          PrefKeys.medicineReminderScheduledNotificationIds,
        ),
        <String>['11', '12'],
      );
    },
  );

  test(
    'sync provider clears notifications after medication reminders are turned off',
    () async {
      KvTestStore.install(
        seed: <String, Object>{
          PrefKeys.medicineReminderScheduledNotificationIds: <String>[
            '21',
            '22',
          ],
        },
      );
      final gateway = _FakeLocalNotificationGateway();
      final reminderSource = _FakeReminderSource([
        _reminder(id: 'reminder-1', hour: 10),
      ]);
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
          notificationPreferencesRepositoryProvider.overrideWithValue(
            _FakeNotificationPreferencesRepository(),
          ),
          localeControllerProvider.overrideWith(
            () => _StaticLocaleController(),
          ),
          localNotificationGatewayProvider.overrideWithValue(gateway),
          medicineReminderNotificationNowProvider.overrideWithValue(() => now),
          medicineReminderRemoteDataSourceProvider.overrideWithValue(
            reminderSource,
          ),
          notificationPermissionServiceProvider.overrideWithValue(
            _FakeNotificationPermissionService(
              state: NotificationPermissionState.granted,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);
      await container.read(medicineReminderNotificationSyncProvider.future);

      gateway.cancelledIds.clear();
      gateway.scheduledCalls.clear();

      await container
          .read(notificationSettingsControllerProvider.notifier)
          .setMedicationReminders(false);

      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(gateway.scheduledCalls, isEmpty);
      expect(gateway.cancelledIds, isNotEmpty);

      final preferences = KvStore.instance;
      expect(
        preferences.getOrNull<List<String>>(
          PrefKeys.medicineReminderScheduledNotificationIds,
        ),
        isEmpty,
      );
    },
  );

  test(
    'sync provider reports active capability when every schedule succeeds',
    () async {
      KvTestStore.install(seed: const <String, Object>{});
      final gateway = _FakeLocalNotificationGateway();
      final reminderSource = _FakeReminderSource([
        _reminder(id: 'reminder-1', hour: 10),
      ]);
      final container = _syncContainer(gateway, reminderSource);
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);
      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(reminderSource.reportedCapabilities, <String>['active']);
    },
  );

  test('sync provider reports unavailable when some schedules fail', () async {
    KvTestStore.install(seed: const <String, Object>{});
    final gateway = _FakeLocalNotificationGateway();
    // The planner allocates FNV-hashed ids, so failing literal ids would
    // never match; fail every schedule instead.
    gateway.failAllSchedules = true;
    final reminderSource = _FakeReminderSource([
      _reminder(id: 'reminder-1', hour: 10),
    ]);
    final container = _syncContainer(gateway, reminderSource);
    addTearDown(container.dispose);

    await container.read(localeControllerProvider.future);
    await container.read(notificationSettingsControllerProvider.future);
    await container.read(medicineReminderSoundProvider.future);
    final syncSub = _keepSyncProviderAlive(container);
    addTearDown(syncSub.close);
    await container.read(medicineReminderNotificationSyncProvider.future);

    expect(gateway.scheduledCalls, isNotEmpty);
    expect(reminderSource.reportedCapabilities, <String>['unavailable']);
  });

  test(
    'sync provider reports unavailable when gateway is not available',
    () async {
      KvTestStore.install(seed: const <String, Object>{});
      final gateway = _FakeLocalNotificationGateway(available: false);
      final reminderSource = _FakeReminderSource([
        _reminder(id: 'reminder-1', hour: 10),
      ]);
      final container = _syncContainer(gateway, reminderSource);
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);
      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(reminderSource.reportedCapabilities, <String>['unavailable']);
    },
  );

  test(
    'sync provider reports disabled when medication reminders are turned off',
    () async {
      KvTestStore.install(seed: const <String, Object>{});
      final gateway = _FakeLocalNotificationGateway();
      final reminderSource = _FakeReminderSource([
        _reminder(id: 'reminder-1', hour: 10),
      ]);
      final container = _syncContainer(gateway, reminderSource);
      addTearDown(container.dispose);

      await container.read(localeControllerProvider.future);
      await container.read(notificationSettingsControllerProvider.future);
      await container.read(medicineReminderSoundProvider.future);
      final syncSub = _keepSyncProviderAlive(container);
      addTearDown(syncSub.close);

      await container
          .read(notificationSettingsControllerProvider.notifier)
          .setMedicationReminders(false);
      await container.read(medicineReminderNotificationSyncProvider.future);

      expect(reminderSource.reportedCapabilities, <String>['disabled']);
    },
  );

  test('sync provider never reports capability when signed out', () async {
    KvTestStore.install(seed: const <String, Object>{});
    final gateway = _FakeLocalNotificationGateway();
    final reminderSource = _FakeReminderSource([
      _reminder(id: 'reminder-1', hour: 10),
    ]);
    final container = ProviderContainer(
      overrides: [
        authSessionProvider.overrideWith(_SignedOutAuthSessionNotifier.new),
        notificationPreferencesRepositoryProvider.overrideWithValue(
          _FakeNotificationPreferencesRepository(),
        ),
        localeControllerProvider.overrideWith(() => _StaticLocaleController()),
        localNotificationGatewayProvider.overrideWithValue(gateway),
        medicineReminderNotificationNowProvider.overrideWithValue(() => now),
        medicineReminderRemoteDataSourceProvider.overrideWithValue(
          reminderSource,
        ),
        notificationPermissionServiceProvider.overrideWithValue(
          _FakeNotificationPermissionService(
            state: NotificationPermissionState.granted,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(localeControllerProvider.future);
    await container.read(notificationSettingsControllerProvider.future);
    await container.read(medicineReminderSoundProvider.future);
    final syncSub = _keepSyncProviderAlive(container);
    addTearDown(syncSub.close);
    await container.read(medicineReminderNotificationSyncProvider.future);

    expect(reminderSource.reportedCapabilities, isEmpty);
  });
}

ProviderContainer _syncContainer(
  _FakeLocalNotificationGateway gateway,
  _FakeReminderSource reminderSource,
) {
  return ProviderContainer(
    overrides: [
      authSessionProvider.overrideWith(_SignedInAuthSessionNotifier.new),
      notificationPreferencesRepositoryProvider.overrideWithValue(
        _FakeNotificationPreferencesRepository(),
      ),
      localeControllerProvider.overrideWith(() => _StaticLocaleController()),
      localNotificationGatewayProvider.overrideWithValue(gateway),
      medicineReminderNotificationNowProvider.overrideWithValue(() => now),
      medicineReminderRemoteDataSourceProvider.overrideWithValue(
        reminderSource,
      ),
      notificationPermissionServiceProvider.overrideWithValue(
        _FakeNotificationPermissionService(
          state: NotificationPermissionState.granted,
        ),
      ),
    ],
  );
}

ProviderSubscription<AsyncValue<void>> _keepSyncProviderAlive(
  ProviderContainer container,
) {
  return container.listen<AsyncValue<void>>(
    medicineReminderNotificationSyncProvider,
    (_, _) {},
    fireImmediately: true,
  );
}

final DateTime now = DateTime(2026, 6, 10, 9);

class _FakeLocalNotificationGateway extends LocalNotificationGateway {
  _FakeLocalNotificationGateway({this.available = true});

  final bool available;
  final cancelledIds = <int>[];
  final scheduledCalls = <_ScheduledCall>[];
  final failingScheduleIds = <int>{};
  bool failAllSchedules = false;

  @override
  Future<bool> ensureInitialized() async => available;

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<bool> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required bool playSound,
    required String channelName,
    required String channelDescription,
    String? payload,
    bool enableVibration = true,
  }) async {
    scheduledCalls.add(
      _ScheduledCall(
        id: id,
        title: title,
        body: body,
        scheduledAt: scheduledAt,
        playSound: playSound,
        channelName: channelName,
        channelDescription: channelDescription,
        payload: payload,
        enableVibration: enableVibration,
      ),
    );
    return !failAllSchedules && !failingScheduleIds.contains(id);
  }
}

class _ScheduledCall {
  const _ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.playSound,
    required this.channelName,
    required this.channelDescription,
    required this.payload,
    required this.enableVibration,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final bool playSound;
  final String channelName;
  final String channelDescription;
  final String? payload;
  final bool enableVibration;
}

class _FakeReminderSource extends MedicineReminderRemoteDataSource {
  _FakeReminderSource(this.items)
    : super(api: MedicineRemindersApi(_fakeDio), dio: _fakeDio);

  static final Dio _fakeDio = Dio(BaseOptions());

  List<MedicineReminderItem> items;
  bool throwOnFetch = false;
  final reportedCapabilities = <String>[];
  final reportedReceipts = <_ReportedReceipt>[];

  @override
  TaskEither<LucentFailure, List<MedicineReminderItem>> fetchAll() {
    if (throwOnFetch) {
      return TaskEither.left(LucentFailure.unknown(message: 'fetch failed'));
    }
    return TaskEither.right(items);
  }

  @override
  TaskEither<LucentFailure, void> reportLocalCapability(String state) {
    reportedCapabilities.add(state);
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, void> reportLocalReceipt({
    required String reminderId,
    required String scheduledDate,
    required String scheduledTime,
  }) {
    reportedReceipts.add(
      _ReportedReceipt(
        reminderId: reminderId,
        date: scheduledDate,
        time: scheduledTime,
      ),
    );
    return TaskEither.right(null);
  }
}

class _ReportedReceipt {
  const _ReportedReceipt({
    required this.reminderId,
    required this.date,
    required this.time,
  });

  final String reminderId;
  final String date;
  final String time;
}

class _FakeNotificationPermissionService extends NotificationPermissionService {
  _FakeNotificationPermissionService({required this.state});

  final NotificationPermissionState state;

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<NotificationPermissionState> getPermissionState() async => state;

  @override
  Future<NotificationPermissionState> requestPermission() async => state;
}

class _SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return AuthSessionState(
      isAuthenticated: true,
      isLoading: false,
      user: AuthUser(
        id: 'user-1',
        email: 'user@example.com',
        nickname: 'Lumi',
        avatar: null,
        emailVerifiedAt: DateTime.parse('2026-01-01T00:00:00Z'),
        createdAt: DateTime.parse('2026-01-01T00:00:00Z'),
        updatedAt: DateTime.parse('2026-01-02T00:00:00Z'),
      ),
    );
  }

  @override
  Future<void> restore() async {}
}

class _SignedOutAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => const AuthSessionState();

  @override
  Future<void> restore() async {}
}

class _StaticLocaleController extends LocaleController {
  @override
  Future<AppLocale> build() async => AppLocale.zhCn;
}

class _FakeNotificationPreferencesRepository
    implements NotificationPreferencesRepository {
  NotificationPreferences _value = const NotificationPreferences.defaults(
    configured: true,
  );

  @override
  TaskEither<LucentFailure, NotificationPreferences> getPreferences() =>
      TaskEither.right(_value);

  @override
  TaskEither<LucentFailure, NotificationPreferences> patchPreferences(
    NotificationPreferencesPatch patch,
  ) {
    _value = _value.apply(patch).copyWith(configured: true);
    return TaskEither.right(_value);
  }
}

MedicineReminderItem _reminder({
  required String id,
  required int hour,
  int minute = 0,
}) {
  return MedicineReminderItem(
    id: id,
    currentMedicineId: 'med-1',
    label: '阿托伐他汀',
    scheduledHour: hour,
    scheduledMinute: minute,
    daysOfWeek: null,
    startDate: null,
    endDate: null,
    isActive: true,
    note: '饭后服用',
    createdAt: '2026-06-01T00:00:00.000Z',
    updatedAt: '2026-06-01T00:00:00.000Z',
  );
}
