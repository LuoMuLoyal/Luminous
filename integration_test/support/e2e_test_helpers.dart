import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:lucent_api/lucent_api.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/bootstrap.dart';
import 'package:luminous/app/composition/auth/auth.dart';
import 'package:luminous/app/composition/health_context/health_context.dart';
import 'package:luminous/app/composition/health_event/health_event.dart';
import 'package:luminous/app/composition/medicine/workspace.dart';
import 'package:luminous/app/composition/mine/mine.dart'
    show mineRepositoryProvider;
import 'package:luminous/app/composition/notification/unread_count.dart'
    show notificationUnreadCountProvider;
import 'package:luminous/app/composition/record/record_access.dart';
import 'package:luminous/app/composition/review/review.dart'
    show reviewRepositoryProvider;
import 'package:luminous/app/composition/settings/notification_permission.dart';
import 'package:luminous/app/composition/snapshot/health_context.dart';
import 'package:luminous/app/composition/snapshot/legal.dart';
import 'package:luminous/app/composition/snapshot/record.dart';
import 'package:luminous/app/composition/today/today_suggestion.dart';
import 'package:luminous/app/router.dart';
import 'package:luminous/core/design/color/semantic_color.dart';
import 'package:luminous/core/network/client/client_providers.dart'
    show
        lucentBaseUrlProvider,
        lucentDioClientProvider,
        lucentSessionStoreProvider;
import 'package:luminous/core/network/client/dio_client.dart';
import 'package:luminous/core/network/client/session_store.dart';
import 'package:luminous/core/storage/kv_store.dart';
import 'package:luminous/features/auth/data/datasources/auth.dart';
import 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/domain/entities/session.dart';
import 'package:luminous/features/auth/domain/entities/verification_code.dart';
import 'package:luminous/features/auth/domain/repositories/auth.dart';
import 'package:luminous/features/dose/data/datasources/remote.dart';
import 'package:luminous/features/health_context/domain/entities/snapshot.dart';
import 'package:luminous/features/health_context/domain/entities/write_inputs.dart';
import 'package:luminous/features/health_context/domain/repositories/snapshot.dart';
import 'package:luminous/features/health_event/domain/repositories/health_event.dart';
import 'package:luminous/features/legal/domain/entities/doc_type.dart';
import 'package:luminous/features/legal/domain/entities/document.dart';
import 'package:luminous/features/legal/domain/repositories/documents.dart';
import 'package:luminous/features/medicine/domain/entities/workspace.dart';
import 'package:luminous/features/medicine/domain/repositories/workspace.dart';
import 'package:luminous/features/record/domain/entities/candidates.dart';
import 'package:luminous/features/record/domain/entities/dashboard.dart';
import 'package:luminous/features/record/domain/entities/inputs.dart';
import 'package:luminous/features/record/domain/entities/record.dart';
import 'package:luminous/features/record/domain/repositories/daily.dart';
import 'package:luminous/features/record/domain/repositories/record.dart';
import 'package:luminous/features/review/domain/entities/review.dart';
import 'package:luminous/features/review/domain/repositories/review.dart';
import 'package:luminous/features/safety/data/repositories/check.dart'
    show medicineRiskCheckRepositoryProvider;
import 'package:luminous/features/safety/domain/entities/check.dart';
import 'package:luminous/features/safety/domain/repositories/check.dart';
import 'package:luminous/features/search/domain/entities/entities.dart';
import 'package:luminous/features/search/domain/repositories/search.dart';
import 'package:luminous/features/search/presentation/providers/data_access.dart'
    show medicineSearchRepositoryProvider;
import 'package:luminous/features/settings/data/datasources/notification_permission.dart';
import 'package:luminous/features/settings/domain/entities/notification_permission_state.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/presentation/tab.dart';
import 'package:luminous/features/today/domain/entities/suggestion.dart';
import 'package:luminous/features/today/domain/repositories/dashboard.dart';
import 'package:luminous/features/today/presentation/providers/suggestion.dart';
import 'package:luminous/shared/domain/failure.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/feature_mocks.dart';
import '../../test/helpers/kv_test_store.dart';

export 'package:flutter_test/flutter_test.dart';
export 'package:forui/forui.dart';
export 'package:luminous/app/auth_session_adapter.dart'
    show authSessionProvider;
export 'package:luminous/app/composition/review/review.dart'
    show reviewRepositoryProvider;
export 'package:luminous/app/router.dart' show appRouterProvider;
export 'package:luminous/features/auth/domain/entities/auth_verification_scene.dart'
    show AuthVerificationScene;
export 'package:luminous/features/health_context/domain/entities/write_inputs.dart';
export 'package:luminous/features/legal/domain/entities/doc_type.dart';
export 'package:luminous/features/legal/domain/entities/document.dart';
export 'package:luminous/features/legal/domain/repositories/documents.dart';
export 'package:luminous/features/record/domain/entities/inputs.dart'
    show dailyRecordNoChange;
export 'package:luminous/features/record/domain/entities/record.dart'
    show DailyRecordKind;
export 'package:luminous/features/settings/data/datasources/notification_permission.dart';
export 'package:material_ui/material_ui.dart';

export '../../test/helpers/feature_mocks.dart'
    show MockReviewDashboardRepository;

Future<ProviderContainer> pumpOfflineApp(
  WidgetTester tester, {
  AuthSessionNotifier Function()? authSessionOverride,
  AuthRepository? authRepository,
  HealthContextRepository? healthContextRepository,
  HealthEventRepository? healthEventRepository,
  MedicineRiskCheckRepository? medicineRiskCheckRepository,
  NotificationPermissionService? notificationPermissionService,
  DailyRecordRepository? dailyRecordRepository,
  RecordRepository? recordRepository,
  ReviewRepository? reportRepository,
  ReviewRepository? reviewRepository,
  MedicineWorkspaceRepository? medicineWorkspaceRepository,
  DoseLogRemoteDataSource? doseLogRemoteDataSource,
  LegalRepository? legalRepository,
  TodayRepository? todayRepository,
  TodaySuggestionBundle? todaySuggestionBundle,
}) async {
  KvTestStore.install(seed: const <String, Object>{});
  final prefs = KvStore.instance;
  await prefs.clear();
  await prefs.set('app.locale', 'zh-CN');
  final sessionStore = _MemorySessionStore();
  final container = ProviderContainer(
    overrides: [
      authSessionProvider.overrideWith(
        authSessionOverride ?? _NoopRestoreAuthSessionNotifier.new,
      ),
      lucentBaseUrlProvider.overrideWithValue('http://localhost'),
      lucentSessionStoreProvider.overrideWithValue(sessionStore),
      // Override the Dio client to clear interceptors on disposal. This
      // prevents UnmountedRefException (AuthInterceptor using a disposed
      // ref) when the ProviderContainer is disposed between tests.
      lucentDioClientProvider.overrideWith((ref) {
        final client = LucentDioClient(
          baseUrl: 'http://localhost',
          sessionStore: sessionStore,
          localeResolver: () => 'zh-CN',
        );
        ref.onDispose(() {
          client.dio.interceptors.clear();
        });
        return client;
      }),
      notificationUnreadCountProvider.overrideWith((ref) => Future.value(0)),
      if (authRepository != null)
        authRepositoryProvider.overrideWithValue(authRepository),
      if (healthContextRepository != null) ...[
        healthContextRepositoryProvider.overrideWithValue(
          healthContextRepository,
        ),
        healthContextSnapshotProvider.overrideWith((ref) async {
          final result = await healthContextRepository
              .fetchHealthContext()
              .run();
          return result.fold(
            (failure) => throw failure,
            (snapshot) => snapshot,
          );
        }),
      ] else ...[
        healthContextSnapshotProvider.overrideWith(
          (ref) => Future.value(_emptyHealthContextSnapshot),
        ),
      ],
      medicineRiskCheckRepositoryProvider.overrideWithValue(
        medicineRiskCheckRepository ?? const E2eMedicineRiskCheckRepository(),
      ),
      if (todaySuggestionBundle != null)
        todaySuggestionProvider.overrideWith(
          () => _FixtureTodaySuggestionNotifier(todaySuggestionBundle),
        ),
      if (notificationPermissionService != null)
        notificationPermissionServiceProvider.overrideWithValue(
          notificationPermissionService,
        ),
      if (dailyRecordRepository != null)
        dailyRecordRepositoryProvider.overrideWithValue(dailyRecordRepository),
      if (doseLogRemoteDataSource != null)
        doseLogRemoteDataSourceProvider.overrideWithValue(
          doseLogRemoteDataSource,
        ),
      // Default to the empty-state mock; callers that need populated dashboard
      // content pass [todayRepository] instead (see screenshot fixtures).
      todayRepositoryProvider.overrideWithValue(
        todayRepository ?? const MockTodayRepository(),
      ),
      if (reportRepository != null)
        reviewRepositoryProvider.overrideWithValue(reportRepository),
      if (healthEventRepository != null)
        healthEventRepositoryProvider.overrideWithValue(healthEventRepository),
      if (reviewRepository != null)
        reviewRepositoryProvider.overrideWithValue(reviewRepository),
      recordRepositoryProvider.overrideWithValue(
        recordRepository ?? const MockRecordRepository(),
      ),
      medicineWorkspaceRepositoryProvider.overrideWithValue(
        medicineWorkspaceRepository ?? const MockMedicineWorkspaceRepository(),
      ),
      mineRepositoryProvider.overrideWithValue(const MockMineRepository()),
      medicineSearchRepositoryProvider.overrideWithValue(
        const MockMedicineSearchRepository(),
      ),
      if (legalRepository != null)
        legalRepositoryProvider.overrideWithValue(legalRepository),
    ],
  );
  addTearDown(container.dispose);

  container.read(appRouterProvider).go('/');

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LuminousApp()),
  );

  await settleE2e(tester);
  return container;
}

Future<void> settleE2e(
  WidgetTester tester, {
  Duration duration = const Duration(milliseconds: 100),
  int frames = 6,
}) async {
  for (var i = 0; i < frames; i += 1) {
    await tester.pump(duration);
  }
}

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 5),
  Duration step = const Duration(milliseconds: 100),
}) async {
  final endTime = tester.binding.clock.fromNowBy(timeout);

  do {
    await tester.pump(step);
    if (tester.any(finder)) {
      return;
    }
  } while (tester.binding.clock.now().isBefore(endTime));

  fail('Timed out waiting for $finder');
}

Future<void> openTab(WidgetTester tester, String label) async {
  final shellTab = _shellTabForLabel(label);
  if (shellTab != null) {
    await openShellTab(tester, shellTab);
    return;
  }

  final tab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  await tester.tap(tab);
  await settleE2e(tester);
}

Future<void> openShellTab(
  WidgetTester tester,
  TabId tab, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final tabFinder = find.byKey(shellTabKey(tab));
  await pumpUntilFound(tester, tabFinder, timeout: timeout);
  await tester.ensureVisible(tabFinder);
  await settleE2e(tester);
  await tester.tap(tabFinder);
  await settleE2e(tester);
}

Future<void> openSettings(WidgetTester tester) async {
  await openShellTab(tester, TabId.mine);
  await tester.tap(find.byKey(const Key('mine-settings-action')));
  await settleE2e(tester);
  expect(find.text('设置'), findsWidgets);
}

Future<void> tapSettingsFooterAction(WidgetTester tester) async {
  await tapVisible(tester, find.byKey(const Key('settings-footer-action')));
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await pumpUntilFound(tester, finder);
  await tester.ensureVisible(finder);
  await settleE2e(tester);
  await tester.tap(finder);
  await settleE2e(tester);
}

Future<void> openLoginFromSignedOutMine(WidgetTester tester) async {
  await openShellTab(tester, TabId.mine);

  final loginAction = find.byKey(const Key('mine-readiness-action'));
  await tapVisible(tester, loginAction);

  expect(find.text('邮箱'), findsWidgets);
  expect(find.widgetWithText(FButton, '登录'), findsOneWidget);
}

Future<void> tapMedicineDoseAction(WidgetTester tester, String label) async {
  final actionKey = switch (label) {
    '跳过' || 'Skipped' => 'medicine-plan-dose-action-skipped',
    _ => 'medicine-plan-dose-action-taken',
  };
  final action = find.byKey(Key(actionKey));
  await pumpUntilFound(tester, action);
  await tester.ensureVisible(action);
  await settleE2e(tester);
  await tester.tap(action);
  await settleE2e(tester);
}

String todayDateString() {
  final today = DateTime.now();
  return '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
}

Finder switchIn(Finder parent) {
  return find.descendant(of: parent, matching: find.byType(Switch)).first;
}

bool readSwitchValue(WidgetTester tester, Finder finder) {
  final switchFinder = finder.evaluate().first.widget is Switch
      ? finder
      : find.descendant(of: finder, matching: find.byType(Switch)).first;
  return tester.widget<Switch>(switchFinder).value;
}

Future<void> openMineProfileEntry(WidgetTester tester, String label) async {
  await openShellTab(tester, TabId.mine);
  final archiveSection = find.byKey(const Key('mine-archive-section'));
  await pumpUntilFound(tester, archiveSection);
  expect(archiveSection, findsOneWidget);

  final entry = find.descendant(of: archiveSection, matching: find.text(label));
  await tapVisible(tester, entry);
}

TabId? _shellTabForLabel(String label) {
  return switch (label.trim().toLowerCase()) {
    'today' || '今天' || '今日' => TabId.today,
    'record' || '记录' => TabId.record,
    'medicine' || '用药' => TabId.medicine,
    'report' || '报告' => TabId.review,
    'mine' || '我的' || 'account' => TabId.mine,
    _ => null,
  };
}

class _NoopRestoreAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return const AuthSessionState();
  }

  @override
  Future<void> restore() async {}
}

/// Serves a fixed, fully-populated suggestion bundle so screenshot captures
/// show real suggestion cards instead of the empty state.
class _FixtureTodaySuggestionNotifier extends TodaySuggestionNotifier {
  _FixtureTodaySuggestionNotifier(this._bundle);

  final TodaySuggestionBundle _bundle;

  @override
  Future<TodaySuggestionBundle?> build() async => _bundle;
}

class SignedInAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return AuthSessionState(
      isAuthenticated: true,
      isLoading: false,
      user: AuthUser(
        id: 'e2e-user-1',
        email: 'e2e@example.com',
        nickname: 'E2E User',
        avatar: null,
        emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        hasPassword: true,
        createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
        updatedAt: DateTime.parse('2026-06-06T00:00:00Z'),
      ),
    );
  }

  @override
  Future<void> restore() async {}
}

class SignedInWithLogtoIdentityAuthSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSessionState build() {
    return AuthSessionState(
      isAuthenticated: true,
      isLoading: false,
      user: AuthUser(
        id: 'e2e-user-1',
        email: 'e2e@example.com',
        nickname: 'E2E User',
        avatar: null,
        emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        hasPassword: true,
        linkedIdentities: [
          AuthLinkedIdentity(
            id: 'e2e-identity-1',
            provider: 'logto',
            email: null,
            emailVerifiedAt: null,
            linkedAt: DateTime.parse('2026-06-06T01:00:00Z'),
          ),
        ],
        createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
        updatedAt: DateTime.parse('2026-06-06T00:00:00Z'),
      ),
    );
  }

  @override
  Future<void> restore() async {}
}

class E2eLucentAuthRepository extends LucentAuthRepository {
  E2eLucentAuthRepository()
    : super(
        LucentClient(
          LucentApi(dio: Dio(BaseOptions(baseUrl: 'http://localhost'))),
        ),
        _MemorySessionStore(),
        // Never exercised: the fake overrides refreshSession.
        () async => const LucentSessionTokens(
          accessToken: 'e2e-at',
          refreshToken: 'e2e-rt',
        ),
      );

  String? loginEmail;
  String? loginPassword;
  String? loginCode;
  String? registerEmail;
  String? registerPassword;
  String? registerCode;
  String? registerNickname;
  String? sentCodeEmail;
  AuthVerificationScene? sentCodeScene;
  String? forgotPasswordEmail;
  String? resetPasswordEmail;
  String? resetPasswordCode;
  String? resetPasswordValue;
  String? changeEmailNewEmail;
  String? changeEmailCode;
  String? updateProfileNickname;
  String? updateProfileAvatar;
  String? changePasswordPassword;
  String? changePasswordNewPassword;
  String? deleteAccountPassword;
  String? unlinkIdentityId;

  /// Set this to a non-null value to enable password validation in
  /// [requestDataExport]. When set, the fake returns
  /// `AUTH_PASSWORD_INVALID` if the supplied password doesn't match.
  String? expectDataExportPassword;
  bool logoutCalled = false;

  @override
  TaskEither<LucentFailure, List<AuthProvider>> listAuthProviders() {
    return TaskEither.right(const <AuthProvider>[
      AuthProvider(id: OAuthProviderId.logto, kind: AuthProviderKind.oauth),
      AuthProvider(
        id: OAuthProviderId.pocketId,
        kind: AuthProviderKind.passkey,
      ),
    ]);
  }

  @override
  TaskEither<LucentFailure, AuthSession> login({
    required String email,
    String? password,
    String? code,
  }) {
    loginEmail = email;
    loginPassword = password;
    loginCode = code;
    return TaskEither.right(
      AuthSession(
        user: AuthUser(
          id: 'e2e-auth-user-1',
          email: email,
          nickname: 'E2E Auth User',
          avatar: null,
          emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
          hasPassword: true,
          createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
          updatedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        ),
        accessToken: 'e2e-access-token',
        refreshToken: 'e2e-refresh-token',
        expiresInSeconds: 3600,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AuthSession> register({
    required String email,
    required String password,
    required String code,
    String? nickname,
  }) {
    registerEmail = email;
    registerPassword = password;
    registerCode = code;
    registerNickname = nickname;
    return TaskEither.right(
      AuthSession(
        user: AuthUser(
          id: 'e2e-register-user-1',
          email: email,
          nickname: nickname,
          avatar: null,
          emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
          hasPassword: true,
          createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
          updatedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        ),
        accessToken: 'e2e-register-access-token',
        refreshToken: 'e2e-register-refresh-token',
        expiresInSeconds: 3600,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, VerificationCooldown> sendVerificationCode({
    required String email,
    required AuthVerificationScene scene,
  }) {
    sentCodeEmail = email;
    sentCodeScene = scene;
    return TaskEither.right(
      const VerificationCooldown(message: 'sent', cooldownSeconds: 60),
    );
  }

  @override
  TaskEither<LucentFailure, VerificationCooldown> forgotPassword({
    required String email,
  }) {
    forgotPasswordEmail = email;
    return TaskEither.right(
      const VerificationCooldown(message: 'sent', cooldownSeconds: 60),
    );
  }

  @override
  TaskEither<LucentFailure, void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) {
    resetPasswordEmail = email;
    resetPasswordCode = code;
    resetPasswordValue = password;
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, AuthUser> changeEmail({
    required String newEmail,
    required String code,
    required String password,
    required AuthUser currentUser,
  }) {
    changeEmailNewEmail = newEmail;
    changeEmailCode = code;
    return TaskEither.right(
      currentUser.copyWith(
        email: newEmail,
        emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        updatedAt: DateTime.parse('2026-06-06T02:00:00Z'),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, AuthUser> updateAccountProfile({
    String? nickname,
    String? avatar,
  }) {
    updateProfileNickname = nickname;
    updateProfileAvatar = avatar;
    return TaskEither.right(
      AuthUser(
        id: 'e2e-user-1',
        email: 'e2e@example.com',
        nickname: nickname,
        avatar: avatar,
        emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        hasPassword: true,
        createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
        updatedAt: DateTime.parse('2026-06-06T01:00:00Z'),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, void> changePassword({
    required String password,
    required String newPassword,
  }) {
    changePasswordPassword = password;
    changePasswordNewPassword = newPassword;
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, void> deleteAccount({
    String? password,
    String? code,
  }) {
    deleteAccountPassword = password;
    return TaskEither.right(null);
  }

  @override
  TaskEither<LucentFailure, AuthUser> unlinkIdentity({
    required String identityId,
    required String password,
  }) {
    unlinkIdentityId = identityId;
    return TaskEither.right(
      AuthUser(
        id: 'e2e-user-1',
        email: 'e2e@example.com',
        nickname: 'E2E User',
        avatar: null,
        emailVerifiedAt: DateTime.parse('2026-06-06T00:00:00Z'),
        hasPassword: true,
        linkedIdentities: const [],
        createdAt: DateTime.parse('2026-06-06T00:00:00Z'),
        updatedAt: DateTime.parse('2026-06-06T03:00:00Z'),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, ExportRequestData> requestDataExport({
    required CreateRequestRequestKindEnum kind,
    required CreateRequestRequestFormatEnum format,
    required CreateRequestRequestRangeEnum range,
    required String password,
  }) {
    // S-4: When expectDataExportPassword is set, validate the password so
    // E2E tests can assert the bad-password failure path.
    // An empty password when expectDataExportPassword is set is treated as
    // invalid (AUTH_PASSWORD_INVALID), not silently accepted.
    if (expectDataExportPassword != null) {
      assert(
        password.isNotEmpty,
        'requestDataExport: password must not be empty when '
        'expectDataExportPassword is set',
      );
      if (password != expectDataExportPassword) {
        return TaskEither.left(
          const LucentFailure(
            kind: LucentFailureKind.authentication,
            message: 'Password is invalid.',
            code: 'AUTH_PASSWORD_INVALID',
            statusCode: 403,
          ),
        );
      }
    }
    return TaskEither.right(
      ExportRequestData(
        id: 'e2e-export-1',
        kind: ExportRequestDataKindEnum.hospital,
        format: ExportRequestDataFormatEnum.pdf,
        range: ExportRequestDataRangeEnum.last7Days,
        status: ExportRequestDataStatusEnum.requested,
        requestedAt: DateTime.now().toUtc().toIso8601String(),
        // Regenerated client marks the nullable trailing fields as required
        // constructor params; the fake's export is only just created.
        completedAt: null,
        downloadUrl: null,
        fileName: null,
        fileSizeBytes: null,
        errorMessage: null,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, void> logout() {
    logoutCalled = true;
    return TaskEither.right(null);
  }
}

class _MemorySessionStore implements LucentSessionStore {
  LucentSessionTokens? tokens;

  @override
  Future<void> clear() async {
    tokens = null;
  }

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

class E2eNotificationPermissionService extends NotificationPermissionService {
  E2eNotificationPermissionService({
    this.state = NotificationPermissionState.unsupported,
  });

  final NotificationPermissionState state;
  int requestCount = 0;

  @override
  Future<void> ensureInitialized() async {}

  @override
  Future<NotificationPermissionState> getPermissionState() async {
    return state;
  }

  @override
  Future<NotificationPermissionState> requestPermission() async {
    requestCount += 1;
    return state;
  }
}

class E2eMedicineRiskCheckRepository implements MedicineRiskCheckRepository {
  const E2eMedicineRiskCheckRepository();

  @override
  TaskEither<LucentFailure, MedicineRiskCheckRecords> getRecords() {
    return TaskEither.right(const MedicineRiskCheckRecords());
  }

  @override
  TaskEither<LucentFailure, MedicineRiskCheckRecord> runCheck(
    MedicineRiskCheckType type,
  ) {
    return TaskEither.right(
      MedicineRiskCheckRecord(
        checkType: type,
        result: const MedicineRiskCheckResult(
          currentMedicineCount: 0,
          checkedMedicineCount: 0,
          findings: [],
          coverageIssues: [],
        ),
        riskScore: 0,
        riskLevel: MedicineRiskLevel.safe,
        isStale: false,
        createdAt: DateTime.fromMillisecondsSinceEpoch(0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0),
      ),
    );
  }

  @override
  TaskEither<LucentFailure, MedicineRiskCheckResult> runPrecheck({
    required String source,
    required String sourceRefId,
  }) {
    return TaskEither.right(
      const MedicineRiskCheckResult(
        currentMedicineCount: 0,
        checkedMedicineCount: 0,
        findings: [],
        coverageIssues: [],
      ),
    );
  }
}

class E2eHealthContextRepository implements HealthContextRepository {
  HealthProfileUpdateInput? profileUpdate;
  HealthAllergyWriteInput? allergyCreate;
  HealthConditionWriteInput? conditionCreate;
  CurrentMedicineWriteInput? medicineCreate;

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> fetchHealthContext() =>
      TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateProfile(
    HealthProfileUpdateInput input,
  ) {
    profileUpdate = input;
    return TaskEither.right(_emptyHealthContextSnapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createAllergy(
    HealthAllergyWriteInput input,
  ) {
    allergyCreate = input;
    return TaskEither.right(_emptyHealthContextSnapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateAllergy(
    String id,
    HealthAllergyUpdateInput input,
  ) => TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteAllergy(String id) =>
      TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCondition(
    HealthConditionWriteInput input,
  ) {
    conditionCreate = input;
    return TaskEither.right(_emptyHealthContextSnapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCondition(
    String id,
    HealthConditionUpdateInput input,
  ) => TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCondition(String id) =>
      TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCurrentMedicine(
    CurrentMedicineWriteInput input,
  ) {
    medicineCreate = input;
    return TaskEither.right(_emptyHealthContextSnapshot);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCurrentMedicine(
    String id,
    CurrentMedicineUpdateInput input,
  ) => TaskEither.right(_emptyHealthContextSnapshot);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCurrentMedicine(
    String id,
  ) => TaskEither.right(_emptyHealthContextSnapshot);
}

class E2eRecordRepository implements RecordRepository {
  final requestedDates = <DateTime>[];

  @override
  TaskEither<LucentFailure, RecordDashboard> fetchDashboard(
    DateTime selectedDate, {
    RecordEntryType? filterType,
  }) {
    requestedDates.add(selectedDate);
    return const MockRecordRepository()
        .fetchDashboard(selectedDate, filterType: filterType)
        .map(
          (mock) => RecordDashboard(
            selectedDate: selectedDate,
            selectedDay: selectedDate.day,
            monthDays: mock.monthDays,
            quickActions: mock.quickActions,
            summary: mock.summary,
            filters: mock.filters,
            timeline: const [
              RecordTimelineEntry(
                time: '09:45',
                type: RecordEntryType.vitals,
                iconName: 'heart',
                accent: SemanticColor.destructive,
                softColor: SemanticColor.neutral,
                titleKey: RecordCopyKey.typeVitals,
                rawTitle: 'E2E blood pressure',
                value: '118/76 mmHg',
                recordId: 'e2e-record-1',
              ),
            ],
            trends: mock.trends,
          ),
        );
  }

  @override
  Future<RecordDashboard> signedOutDashboard(
    DateTime selectedDate, {
    RecordEntryType? filterType,
  }) => Future.value(RecordDashboard.signedOut(selectedDate));
}

class E2eDailyRecordRepository implements DailyRecordRepository {
  String? getCalledWith;
  String? updateCalledWith;
  String? deleteCalledWith;
  DailyRecordCreateInput? createInput;
  DailyRecordUpdateInput? updateInput;

  @override
  TaskEither<LucentFailure, DailyRecordListData> fetchRecords(
    String date, {
    String? kind,
    int page = 1,
    int pageSize = 50,
  }) => TaskEither.right(const DailyRecordListData(items: [_record], total: 1));

  @override
  TaskEither<LucentFailure, DailyRecordSummaryData> fetchSummary(String date) =>
      TaskEither.right(const DailyRecordSummaryData(summaries: []));

  @override
  TaskEither<LucentFailure, DailyRecordItem> get(String id) {
    getCalledWith = id;
    return TaskEither.right(_record);
  }

  @override
  TaskEither<LucentFailure, DailyRecordAttachmentInput> uploadImage(
    DailyRecordImageUploadInput input,
  ) => TaskEither.right(
    DailyRecordAttachmentInput(
      objectKey: 'daily-records/e2e/test.jpg',
      fileName: input.fileName,
      contentType: input.contentType,
      sizeBytes: input.sizeBytes,
      publicUrl: 'https://cdn.example.com/e2e.jpg',
    ),
  );

  @override
  TaskEither<LucentFailure, DailyRecordCandidateResult> generateCandidates({
    required String text,
    required String occurredAt,
  }) => TaskEither.right(
    const DailyRecordCandidateResult(
      locale: 'zh-CN',
      generatedAt: '2026-06-14T00:00:00.000Z',
      confirmationHint: '确认后再保存。',
      items: <DailyRecordCandidateItem>[],
    ),
  );

  @override
  TaskEither<LucentFailure, DailyRecordItem> create(
    DailyRecordCreateInput input,
  ) {
    createInput = input;
    return TaskEither.right(_record);
  }

  @override
  TaskEither<LucentFailure, DailyRecordItem> update(
    String id,
    DailyRecordUpdateInput input,
  ) {
    updateCalledWith = id;
    updateInput = input;
    return TaskEither.right(_record);
  }

  @override
  TaskEither<LucentFailure, void> delete(String id) {
    deleteCalledWith = id;
    return TaskEither.right(null);
  }

  static const _record = DailyRecordItem(
    id: 'e2e-record-1',
    kind: DailyRecordKind.vital,
    occurredAt: '2026-06-06T09:45:00',
    title: 'E2E blood pressure',
    value: '118/76',
    unit: 'mmHg',
    note: 'E2E detail note',
    source: 'manual',
    createdAt: '2026-06-06T09:45:00',
    updatedAt: '2026-06-06T10:00:00',
  );
}

class E2eMedicineWorkspaceRepository implements MedicineWorkspaceRepository {
  @override
  TaskEither<LucentFailure, MedicineWorkspace> fetchWorkspace() {
    return const MockMedicineWorkspaceRepository().fetchWorkspace().map(
      (mock) => MedicineWorkspace(
        hero: mock.hero,
        quickActions: mock.quickActions,
        plan: const MedicinePlanSurface(
          items: [
            MedicinePlanItem(
              color: SemanticColor.primary,
              nameKey: MedicineCopy.genericName,
              dosageKey: MedicineCopy.genericDosage,
              scheduleKey: MedicineCopy.genericSchedule,
              slots: [
                MedicineDoseSlot(
                  rawTime: '08:00',
                  statusKey: MedicineCopy.doseStatusPending,
                  status: MedicineDoseStatus.pending,
                ),
              ],
              stateKey: MedicineCopy.statusStable,
              stateColor: SemanticColor.primary,
              rawName: 'E2E medicine',
              rawDosage: '1 tablet',
              rawSchedule: 'morning',
              rawState: 'pending',
              todayStatus: MedicineDoseStatus.pending,
              currentMedicineId: 'e2e-medicine-1',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Future<MedicineWorkspace> get signedOutWorkspace =>
      Future.value(MedicineWorkspace.signedOut());
}

class E2eDoseLogRemoteDataSource extends DoseLogRemoteDataSource {
  E2eDoseLogRemoteDataSource()
    : super(
        api: MedicineDoseLogsApi(Dio(BaseOptions())),
        dio: Dio(BaseOptions()),
      );

  String? createCurrentMedicineId;
  String? createStatus;
  String? createDate;
  String? markCurrentMedicineId;
  String? markStatus;
  String? markDate;

  /// 已写入的剂量条目（按 scheduledFor 日期留存），供
  /// [fetchForDate] 返回——CachedDoseLogDataSource.mark 成功后经
  /// `_refreshCache` 调 fetchForDate，若不覆盖会走真实 HTTP（DioException
  /// → 幻影 pending-sync 条目 + 失败 toast 噪声）。
  final List<DoseLogItem> _itemsByDate = [];

  Future<DoseLogItem> markForDate(
    String currentMedicineId,
    String status,
    String date,
  ) async {
    return create(currentMedicineId, status, date);
  }

  @override
  Future<List<DoseLogItem>> fetchForDate(String date) async {
    return _itemsByDate
        .where((item) => item.scheduledFor == date)
        .toList(growable: false);
  }

  @override
  Future<DoseLogItem> create(
    String currentMedicineId,
    String status,
    String date,
  ) async {
    createCurrentMedicineId = currentMedicineId;
    createStatus = status;
    createDate = date;
    final item = _item(currentMedicineId, status, date);
    _itemsByDate.add(item);
    return item;
  }

  @override
  Future<DoseLogItem> mark({
    required String currentMedicineId,
    required String status,
    required String date,
    String? reminderId,
    String? scheduledTime,
  }) async {
    markCurrentMedicineId = currentMedicineId;
    markStatus = status;
    markDate = date;
    final item = _item(currentMedicineId, status, date);
    _itemsByDate.add(item);
    return item;
  }

  DoseLogItem _item(String currentMedicineId, String status, String date) {
    return DoseLogItem(
      id: 'e2e-dose-log-1',
      currentMedicineId: currentMedicineId,
      status: DoseLogStatus.values.firstWhere((item) => item.name == status),
      scheduledFor: date,
      createdAt: '${date}T08:00:00.000Z',
      updatedAt: '',
    );
  }
}

const _emptyHealthContextSnapshot = HealthContextSnapshot(
  summary: HealthSummary(
    age: null,
    onboardingCompleted: false,
    activeAllergyCount: 0,
    conditionCount: 0,
    currentMedicineCount: 0,
    missingCoreProfileFields: <String>[],
  ),
  profile: HealthProfile(
    birthDate: null,
    sexAtBirth: null,
    heightCm: null,
    weightKg: null,
    activityLevel: null,
    dietaryPreferences: null,
    locale: null,
    timezone: null,
    unitSystem: null,
    onboardingCompletedAt: null,
    extras: <String, dynamic>{},
  ),
  allergies: <AllergyItem>[],
  conditions: <ConditionItem>[],
  currentMedicines: <CurrentMedicineItem>[],
);

/// Test-only mock with demo data prefixed to avoid confusion with real data.
class MockMedicineSearchRepository implements MedicineSearchRepository {
  const MockMedicineSearchRepository();

  @override
  TaskEither<LucentFailure, List<MedicineSearchResult>> search({
    required String query,
    required MedicineSearchSource source,
    int page = 1,
    int pageSize = 20,
  }) {
    return TaskEither.right(const [
      MedicineSearchResult(
        id: '__mock_cn_ibuprofen__',
        source: MedicineSearchSource.cn,
        name: '[DEMO] 布洛芬片',
        subtitle: '[DEMO] 0.2g*12片 · 示例药业',
        summary: '[DEMO] 示例摘要，仅用于测试搜索界面。',
        tags: <String>['示例标签'],
        matchType: MedicineSearchMatchType.ingredient,
      ),
      MedicineSearchResult(
        id: '__mock_cn_acetaminophen__',
        source: MedicineSearchSource.cn,
        name: '[DEMO] 对乙酰氨基酚片',
        subtitle: '[DEMO] 0.5g*20片 · 示例药业',
        summary: '[DEMO] 示例摘要，仅用于测试搜索界面。',
        tags: <String>['示例标签'],
        matchType: MedicineSearchMatchType.ingredient,
      ),
    ]);
  }

  @override
  TaskEither<LucentFailure, MedicineSearchSafetyPreview?> fetchDetail(
    String id,
    MedicineSearchSource source,
  ) {
    return TaskEither.right(
      const MedicineSearchSafetyPreview(
        title: '[DEMO] Ibuprofen',
        conditions: ['[DEMO] 安全提示示例'],
        checklist: ['[DEMO] 已阅读示例说明'],
      ),
    );
  }
}

/// E2E mock for [LegalRepository] that returns test data.
class E2eLegalRepository implements LegalRepository {
  E2eLegalRepository();

  @override
  TaskEither<LucentFailure, List<LegalDocumentSummary>> findAll() {
    return TaskEither.right(const [
      LegalDocumentSummary(
        docType: LegalDocType.terms,
        title: 'E2E 服务条款',
        updatedAt: '2026-07-01',
      ),
      LegalDocumentSummary(
        docType: LegalDocType.privacy,
        title: 'E2E 隐私政策',
        updatedAt: '2026-07-02',
      ),
      LegalDocumentSummary(
        docType: LegalDocType.disclaimer,
        title: 'E2E 免责声明',
        updatedAt: '2026-07-03',
      ),
    ]);
  }

  @override
  TaskEither<LucentFailure, LegalDocument> findOne(LegalDocType docType) {
    return TaskEither.right(
      LegalDocument(
        docType: docType,
        title: 'E2E ${docType.pathSegment}',
        content: '# E2E ${docType.pathSegment}\n\nThis is a test document.',
        updatedAt: '2026-07-01',
      ),
    );
  }
}

/// Enhanced health context repository that returns a snapshot with existing
/// items, so edit pages can prefill fields.
class E2eHealthContextRepositoryWithItems implements HealthContextRepository {
  E2eHealthContextRepositoryWithItems();

  HealthProfileUpdateInput? profileUpdate;
  HealthAllergyUpdateInput? allergyUpdate;
  String? allergyDeleteId;
  HealthConditionUpdateInput? conditionUpdate;
  String? conditionDeleteId;
  CurrentMedicineUpdateInput? medicineUpdate;
  String? medicineDeleteId;

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> fetchHealthContext() =>
      TaskEither.right(_snapshotWithItems);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateProfile(
    HealthProfileUpdateInput input,
  ) {
    profileUpdate = input;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createAllergy(
    HealthAllergyWriteInput input,
  ) => TaskEither.right(_snapshotWithItems);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateAllergy(
    String id,
    HealthAllergyUpdateInput input,
  ) {
    allergyUpdate = input;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteAllergy(String id) {
    allergyDeleteId = id;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCondition(
    HealthConditionWriteInput input,
  ) => TaskEither.right(_snapshotWithItems);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCondition(
    String id,
    HealthConditionUpdateInput input,
  ) {
    conditionUpdate = input;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCondition(String id) {
    conditionDeleteId = id;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> createCurrentMedicine(
    CurrentMedicineWriteInput input,
  ) => TaskEither.right(_snapshotWithItems);

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> updateCurrentMedicine(
    String id,
    CurrentMedicineUpdateInput input,
  ) {
    medicineUpdate = input;
    return TaskEither.right(_snapshotWithItems);
  }

  @override
  TaskEither<LucentFailure, HealthContextSnapshot> deleteCurrentMedicine(
    String id,
  ) {
    medicineDeleteId = id;
    return TaskEither.right(_snapshotWithItems);
  }
}

const _snapshotWithItems = HealthContextSnapshot(
  summary: HealthSummary(
    age: 28,
    onboardingCompleted: true,
    activeAllergyCount: 1,
    conditionCount: 1,
    currentMedicineCount: 1,
    missingCoreProfileFields: <String>[],
  ),
  profile: HealthProfile(
    birthDate: '1998-06-07',
    sexAtBirth: 'male',
    heightCm: 171,
    weightKg: null,
    activityLevel: null,
    dietaryPreferences: null,
    locale: 'zh-CN',
    timezone: 'Asia/Shanghai',
    unitSystem: 'metric',
    onboardingCompletedAt: '2026-06-06T00:00:00Z',
    extras: <String, dynamic>{},
  ),
  allergies: <AllergyItem>[
    AllergyItem(
      id: 'e2e-allergy-1',
      kind: 'drug',
      label: 'E2E Penicillin',
      reaction: 'rash',
      severity: 'moderate',
      isActive: true,
      note: 'test note',
      createdAt: '2026-06-01T00:00:00Z',
      updatedAt: '2026-06-01T00:00:00Z',
    ),
  ],
  conditions: <ConditionItem>[
    ConditionItem(
      id: 'e2e-condition-1',
      label: 'E2E Asthma',
      status: 'active',
      diagnosedAt: '2020-01-01',
      resolvedAt: null,
      note: 'chronic condition',
      createdAt: '2026-06-01T00:00:00Z',
      updatedAt: '2026-06-01T00:00:00Z',
    ),
  ],
  currentMedicines: <CurrentMedicineItem>[
    CurrentMedicineItem(
      id: 'e2e-medicine-1',
      source: 'manual',
      sourceRefId: null,
      displayName: 'E2E Ibuprofen',
      strengthText: '200mg',
      doseText: '1 tablet',
      route: 'oral',
      startedAt: '2026-01-01',
      endedAt: null,
      isCurrent: true,
      note: 'as needed',
      createdAt: '2026-06-01T00:00:00Z',
      updatedAt: '2026-06-01T00:00:00Z',
    ),
  ],
);

/// Test-only fake [ReviewRepository]：离线 e2e 报告 Tab 数据源。
///
/// `current` / `page` 可变，测试内可先置空（no-event）再置入事件（active /
/// ended）验证 Review 首屏各状态；不连接真实后端。
class E2eReviewRepository implements ReviewRepository {
  E2eReviewRepository({this.current, this.page});

  EventReview? current;
  ReviewEventPage? page;

  int currentCalls = 0;
  int historyCalls = 0;

  @override
  TaskEither<LucentFailure, EventReview?> fetchCurrentReview() {
    currentCalls += 1;
    return TaskEither.right(current);
  }

  @override
  TaskEither<LucentFailure, ReviewEventPage> fetchHistory({
    ReviewEventStatus? status,
    String? cursor,
    int limit = 20,
  }) {
    historyCalls += 1;
    final items = page?.items ?? const <ReviewEvent>[];
    return TaskEither.right(
      ReviewEventPage(
        items: status == null
            ? items
            : items.where((event) => event.status == status).toList(),
        total: status == null ? (page?.total ?? 0) : items.length,
      ),
    );
  }

  @override
  TaskEither<LucentFailure, EventReview> fetchReview(String eventId) {
    throw UnimplementedError('e2e 不需要事件详情回顾');
  }
}
