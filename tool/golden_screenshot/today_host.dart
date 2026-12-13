// Self-contained Today/home pump for golden_screenshot trials.
//
// Lives entirely under tool/golden_screenshot/. Reads simulated_fakes_* as
// data fixtures only — does not import or modify tool/screenshots/generate.dart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/bootstrap.dart';
import 'package:luminous/app/composition/components/registry.dart'
    show compositionProviderOverrides;
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/app/composition/health_event/health_event.dart'
    show healthEventRepositoryProvider;
import 'package:luminous/app/composition/medicine/workspace.dart'
    show medicineWorkspaceRepositoryProvider, reminderRepositoryProvider;
import 'package:luminous/app/composition/mine/mine.dart'
    show mineRepositoryProvider;
import 'package:luminous/app/composition/notification/unread_count.dart'
    show notificationUnreadCountProvider;
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/app/composition/review/review.dart'
    show reviewDashboardRepositoryProvider;
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/app/composition/snapshot/record.dart';
import 'package:luminous/app/composition/today/today_suggestion.dart'
    show todayRepositoryProvider;
import 'package:luminous/app/router.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/assistant/data/repositories/lucent.dart'
    show assistantRepositoryProvider;
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/mine/presentation/providers/sync_failures.dart'
    show mineSyncFailedEntriesProvider;
import 'package:luminous/features/notification/data/repositories/lucent.dart'
    show notificationRepositoryProvider;
import 'package:luminous/features/review/presentation/providers/dashboard.dart'
    show reviewDashboardProvider;
import 'package:luminous/features/review/presentation/providers/review.dart'
    show reviewCurrentProvider, reviewHistoryProvider;
import 'package:luminous/features/today/presentation/providers/suggestion.dart';

import '../../test/helpers/kv_test_store.dart';
import '../screenshots/simulated_fakes_health_event.dart';
import '../screenshots/simulated_fakes_misc.dart';
import '../screenshots/simulated_fakes_review.dart';
import '../screenshots/simulated_fakes_shell_a.dart';
import '../screenshots/simulated_fakes_shell_b.dart';

const _phoneLogical = Size(448, 2992 / 3);
const _phoneDpr = 3.0;

Future<void> prepareTodayHost() async {
  _installPlatformStubs();
  await _loadFonts();
}

Future<ProviderContainer> pumpTodayHome(WidgetTester tester) async {
  tester.view.physicalSize = Size(
    _phoneLogical.width * _phoneDpr,
    _phoneLogical.height * _phoneDpr,
  );
  tester.view.devicePixelRatio = _phoneDpr;
  addTearDown(tester.view.reset);

  // ignore: invalid_use_of_visible_for_testing_member
  KvTestStore.install(seed: const <String, Object>{});
  final prefs = KvStore.instance;
  await prefs.clear();
  await prefs.set('app.locale', 'zh-CN');

  const healthContext = SimulatedHealthContextRepository();

  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      ...compositionProviderOverrides(),
      authSessionProvider.overrideWith(_TrialAuthSessionNotifier.new),
      todayRepositoryProvider.overrideWithValue(
        const SimulatedTodayRepository(),
      ),
      recordRepositoryProvider.overrideWithValue(
        const SimulatedRecordRepository(),
      ),
      dailyRecordRepositoryProvider.overrideWithValue(
        const SimulatedDailyRecordRepository(),
      ),
      mineRepositoryProvider.overrideWithValue(const SimulatedMineRepository()),
      medicineWorkspaceRepositoryProvider.overrideWithValue(
        const SimulatedMedicineWorkspaceRepository(),
      ),
      reviewDashboardRepositoryProvider.overrideWithValue(
        const SimulatedReviewDashboardRepository(),
      ),
      notificationRepositoryProvider.overrideWithValue(
        SimulatedNotificationRepository(),
      ),
      reminderRepositoryProvider.overrideWithValue(
        SimulatedReminderRepository(),
      ),
      assistantRepositoryProvider.overrideWithValue(
        SimulatedAssistantRepository(),
      ),
      healthEventRepositoryProvider.overrideWithValue(
        const SimulatedHealthEventRepository(),
      ),
      healthContextRepositoryProvider.overrideWithValue(healthContext),
      healthContextSnapshotProvider.overrideWith((ref) async {
        final result = await healthContext.fetchHealthContext().run();
        return result.fold((failure) => throw failure, (snapshot) => snapshot);
      }),
      todaySuggestionProvider.overrideWith(
        SimulatedTodaySuggestionNotifier.new,
      ),
      notificationUnreadCountProvider.overrideWith((ref) => Future.value(3)),
      reviewCurrentProvider.overrideWith(
        (ref) async => buildSimulatedEventReview(),
      ),
      reviewHistoryProvider.overrideWith(
        (ref) async => buildSimulatedReviewHistory(),
      ),
      reviewDashboardProvider.overrideWith(
        (ref, query) async =>
            (await const SimulatedReviewDashboardRepository()
                    .fetchDashboard(query)
                    .run())
                .fold((failure) => throw failure, (dashboard) => dashboard),
      ),
      mineSyncFailedEntriesProvider.overrideWith(
        (ref) => simulatedPendingSyncFailures,
      ),
    ],
  );

  container.read(appRouterProvider).go('/');

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const LuminousApp(desktopChrome: false),
    ),
  );
  await _settle(tester);
  return container;
}

Future<void> tearDownTodayHost(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  container.dispose();
  await tester.pump(Duration.zero);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 5));
}

class _TrialAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() => AuthSessionState(
    isAuthenticated: true,
    isLoading: false,
    user: AuthUser(
      id: 'trial-user',
      email: 'chen.jing@example.com',
      nickname: '陈静',
      avatar: null,
      emailVerifiedAt: DateTime.utc(2026, 3, 4),
      hasPassword: true,
      createdAt: DateTime.utc(2026, 2, 18),
      updatedAt: DateTime.utc(2026, 10, 2),
    ),
  );

  @override
  Future<void> restore() async {}
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i += 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void _installPlatformStubs() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(
    const MethodChannel('window_manager'),
    (call) async => switch (call.method) {
      'isMaximized' || 'isFullScreen' || 'isPreventClose' => false,
      'isFocused' => true,
      'getPosition' => const <double>[0, 0],
      'getSize' => <double>[_phoneLogical.width, _phoneLogical.height],
      _ => null,
    },
  );

  final cacheDir = Directory.systemTemp.path;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => switch (call.method) {
      'getApplicationDocumentsDirectory' ||
      'getTemporaryDirectory' ||
      'getApplicationSupportDirectory' ||
      'getLibraryDirectory' => cacheDir,
      _ => null,
    },
  );

  const dbKey = 'c2NyZWVuc2hvdC10cmlhbC1kYi1rZXktMzJieXRlcw==';
  const dbKeyName = 'luminous.db.key';
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final args = call.arguments;
      final key = args is Map ? args['key'] : null;
      return switch (call.method) {
        'read' => key == dbKeyName ? dbKey : null,
        'readAll' => <String, String>{dbKeyName: dbKey},
        'containsKey' => key == dbKeyName,
        'write' || 'delete' || 'deleteAll' => null,
        _ => null,
      };
    },
  );

  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/package_info'),
    (call) async => call.method == 'getAll'
        ? <String, Object?>{
            'appName': 'Luminous',
            'packageName': 'com.devluo.luminous',
            'version': '0.0.0',
            'buildNumber': '0',
            'buildSignature': '',
          }
        : null,
  );

  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (call) async => call.method == 'check' ? <String>['wifi'] : null,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
    (call) async => null,
  );
}

const _cjkFontCandidates = <String>[
  r'C:\Windows\Fonts\Noto Sans SC (TrueType).otf',
  r'C:\Windows\Fonts\NotoSansSC-VF.ttf',
  r'C:\Windows\Fonts\Deng.ttf',
  r'C:\Windows\Fonts\simhei.ttf',
];

Future<void> _loadFonts() async {
  for (final path in _cjkFontCandidates) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = ByteData.sublistView(
      Uint8List.fromList(file.readAsBytesSync()),
    );
    await (FontLoader(
      'packages/forui/Inter',
    )..addFont(Future<ByteData>.value(bytes))).load();
    await (FontLoader('Roboto')..addFont(Future<ByteData>.value(bytes))).load();
    break;
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}
