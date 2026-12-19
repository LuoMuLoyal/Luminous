import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:luminous/app/auth_session_adapter.dart';
import 'package:luminous/app/composition/today/today_suggestion.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/network/config/pref_keys.dart';
import 'package:luminous/core/widgets/common/feedback/refresh_indicator.dart';
import 'package:luminous/core/widgets/common/state_views.dart';
import 'package:luminous/features/health_event/domain/entities/health_event.dart';
import 'package:luminous/features/health_event/presentation/providers/active_event.dart';
import 'package:luminous/features/shell/domain/entities/nav_config.dart';
import 'package:luminous/features/shell/domain/services/nav_rules.dart';
import 'package:luminous/features/today/domain/entities/dashboard.dart';
import 'package:luminous/features/today/presentation/pages/page.dart';
import 'package:luminous/features/today/presentation/providers/dashboard.dart';
import 'package:luminous/features/today/presentation/providers/suggestion.dart';
import 'package:luminous/features/today/presentation/widgets/sections/suggestion_state_views.dart';
import 'package:luminous/features/today/presentation/widgets/views/dashboard_view.dart';
import 'package:luminous/features/today/presentation/widgets/views/skeleton_view.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/composition.dart';
import '../helpers/feature_mocks.dart';
import '../helpers/kv_test_store.dart';
import '../helpers/test_forui_app.dart';
import '../helpers/test_helpers.dart';
import 'test_helpers.dart';

class _EmptyActiveHealthEventNotifier extends ActiveHealthEvent {
  @override
  Future<HealthEvent?> build() async => null;
}

class _TrackingActiveHealthEventNotifier extends ActiveHealthEvent {
  static int refreshCalls = 0;
  static int buildCalls = 0;

  @override
  Future<HealthEvent?> build() async {
    buildCalls++;
    return null;
  }

  @override
  Future<void> refresh() {
    refreshCalls++;
    return super.refresh();
  }
}

void main() {
  setUp(() {
    KvTestStore.install();
  });

  testWidgets(
    'Today page prioritizes primary suggestion above summary on mobile',
    (tester) async {
      _setMobileViewport(tester);

      await tester.pumpWidget(_signedInTodayApp());
      await _settleDashboard(tester);

      final primarySuggestionTop = tester.getTopLeft(
        find.byKey(const Key('today-primary-suggestion-card')),
      );
      final summaryTop = tester.getTopLeft(
        find.byKey(const Key('today-summary-card')),
      );

      expect(primarySuggestionTop.dy, lessThan(summaryTop.dy));
    },
  );

  testWidgets('Empty secondary suggestion slot leaves no phantom section gap', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _EmptyActiveHealthEventNotifier.new,
          ),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            EmptyTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );
    await _settleDashboard(tester);

    // 稍后提醒 区块没有卡片时不占位：它的槽位不能保留自己的下间距，否则
    // 「优先处理」卡片与「今日摘要」标题之间会出现 2×Spacing.xl 的幽灵空隙。
    final emptyStateBottom = tester
        .getRect(find.byType(SuggestionEmptyState))
        .bottom;
    final summaryHeadingTop = tester
        .getRect(find.text(l10n.todayHealthSummaryCardTitle))
        .top;

    expect(summaryHeadingTop - emptyStateBottom, Spacing.lg);
  });

  testWidgets('Preview mode health event slot leaves no phantom section gap', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedOutAuthSessionNotifier.new),
          todaySuggestionProvider.overrideWith(
            EmptyTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );
    await _settleDashboard(tester);

    // 预览态下 健康观察 区块整体不渲染，同样不能留下占位间距。
    final summaryCardBottom = tester
        .getRect(find.byKey(const Key('today-summary-card')))
        .bottom;
    final observationHeadingTop = tester
        .getRect(find.text(l10n.todayObservationSectionTitle))
        .top;

    expect(observationHeadingTop - summaryCardBottom, Spacing.lg);
  });

  testWidgets('Section title and its content sit one titleContentGap apart', (
    tester,
  ) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    final context = tester.element(find.byType(TodayPage));
    final headingBottom = tester
        .getRect(
          find.text(
            AppLocalizations.of(context)!.todayPrimarySuggestionSectionTitle,
          ),
        )
        .bottom;
    final cardTop = tester
        .getRect(find.byKey(const Key('today-primary-suggestion-card')))
        .top;

    // 区块标题与其内容统一走 context.titleContentGap（= Forui borderRadius.lg，14px）。
    expect(cardTop - headingBottom, context.titleContentGap);
  });

  testWidgets('Today page renders action-first mobile dashboard sections', (
    tester,
  ) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    expect(
      find.byKey(const Key('today-primary-suggestion-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('today-secondary-suggestions-card')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('today-summary-card')), findsOneWidget);

    for (final key in [
      'today-observation-card',
      'today-quick-actions-primary',
    ]) {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        220,
        scrollable: _todayDashboardScrollable(),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(Key(key)), findsOneWidget);
    }
  });

  testWidgets('Today loading shows dedicated skeleton placeholder', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final pending = Completer<TodayDashboard>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          todayDashboardProvider.overrideWith((ref) => pending.future),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await tester.pump();

    expect(find.byType(TodaySkeletonView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('today-health-event-skeleton')),
      220,
      scrollable: find.byType(Scrollable),
    );
    expect(
      find.byKey(const Key('today-health-event-skeleton')),
      findsOneWidget,
    );
    expect(find.byType(InlineSkeletonBlock), findsWidgets);
  });

  testWidgets('Today page shows low-data dashboard without crashing', (
    tester,
  ) async {
    _setMobileViewport(tester);

    const emptyDashboard = TodayDashboard(
      user: TodayUserSnapshot(
        moment: TodayDayMoment.morning,
        hasUnreadNotifications: false,
        updatedAtLabel: '--:--',
      ),
      water: TodayWaterSummary(completedCount: 0, targetCount: 8),
      medication: TodayMedicationSummary(
        medicineCount: 0,
        pendingCount: 0,
        nextDoseTimeLabel: '--',
      ),
      vitals: <TodayVitalSummary>[
        TodayVitalSummary(type: TodayVitalType.sleep, valueLabel: '--'),
      ],
      mealSuggestion: TodayMealSuggestion(
        type: TodayMealSuggestionType.highProteinBalancedLunch,
      ),
      environment: TodayEnvironmentSummary(signals: <TodayEnvironmentSignal>[]),
      lumiSuggestion: TodayLumiSuggestion(
        type: TodayLumiSuggestionType.pollenProtection,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _EmptyActiveHealthEventNotifier.new,
          ),
          todayRepositoryProvider.overrideWithValue(
            const StaticTodayRepository(emptyDashboard),
          ),
          todaySuggestionProvider.overrideWith(
            StaticTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await _settleDashboard(tester);

    expect(
      find.byKey(const Key('today-primary-suggestion-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('today-secondary-suggestions-card')),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('today-observation-card')),
      220,
      scrollable: _todayDashboardScrollable(),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('today-observation-card')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today suggestion CTAs stay visible', (tester) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    // The primary card's action label comes from the backend.
    expect(find.text('去确认'), findsOneWidget);
    expect(
      find.byKey(const Key('today-secondary-suggestions-card')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today page uses wide dashboard layout on desktop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    expect(
      find.byKey(
        const PageStorageKey<String>('today-dashboard-desktop-scroll'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('today-primary-suggestion-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('today-secondary-suggestions-card')),
      findsOneWidget,
    );
  });

  testWidgets('desktop pull-to-refresh refreshes active health event', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      tester.view.resetPhysicalSize();
    });
    _TrackingActiveHealthEventNotifier.refreshCalls = 0;
    _TrackingActiveHealthEventNotifier.buildCalls = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _TrackingActiveHealthEventNotifier.new,
          ),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            StaticTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );
    await _settleDashboard(tester);

    // 桌面端同样挂载并刷新 `health_event.active`：组件化后两个形态渲染的是同一份
    // 表面布局，桌面不再有「手写双栏里没有这张卡」的差异。
    expect(_TrackingActiveHealthEventNotifier.buildCalls, 1);

    // 直接触发下拉刷新回调，而不是用 drag 手势：桌面端的表面布局高度随用户编排
    // 变化，`CustomScrollView` 的中心点可能落在视口之外，按坐标拖动会 miss
    // （"would not hit test on the specified widget"），那样测的是手势命中而
    // 不是刷新语义。
    final refreshIndicator = tester.widget<ForuiRefreshIndicator>(
      find.byType(ForuiRefreshIndicator).first,
    );
    await refreshIndicator.onRefresh();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(_TrackingActiveHealthEventNotifier.refreshCalls, 0);
    expect(_TrackingActiveHealthEventNotifier.buildCalls, greaterThan(1));
  });

  testWidgets('Today top bar assistant entry routes to assistant page', (
    tester,
  ) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _EmptyActiveHealthEventNotifier.new,
          ),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            StaticTodaySuggestionNotifier.new,
          ),
        ],
        child: TestForuiRouterApp(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const TodayPage(),
              ),
              GoRoute(
                path: '/assistant',
                builder: (context, state) =>
                    const Scaffold(body: Text('assistant-page')),
              ),
            ],
          ),
        ),
      ),
    );

    await _settleDashboard(tester);

    await tester.tap(find.byKey(const Key('today-assistant-entry')));
    await tester.pumpAndSettle();

    expect(find.text('assistant-page'), findsOneWidget);
  });

  testWidgets('Today top bar hides assistant entry when assistant is in nav', (
    tester,
  ) async {
    final base = completeNavConfig(const NavConfig(), const [
      TabId.today,
      TabId.record,
      TabId.medicine,
      TabId.review,
      TabId.mine,
      TabId.assistant,
    ]);
    final config = NavConfig(
      tabs: [
        for (final tab in base)
          tab.tabId == TabId.assistant
              ? tab.copyWith(isVisible: true)
              : tab.tabId == TabId.mine
              ? tab.copyWith(isVisible: false)
              : tab,
      ],
    );
    KvTestStore.install(seed: {PrefKeys.shellNavConfig: config.toJson()});
    _setMobileViewport(tester);

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    expect(find.byKey(const Key('today-assistant-entry')), findsNothing);
  });

  testWidgets('Signed-out renders preview dashboard without crash', (
    tester,
  ) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedOutAuthSessionNotifier.new),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            StaticTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await _settleDashboard(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('today-summary-card')),
      220,
      scrollable: _todayDashboardScrollable(),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(TodayDashboardView), findsOneWidget);
    expect(find.byKey(const Key('today-summary-card')), findsOneWidget);
  });

  testWidgets('Signed-out summary shows preview hint and no generate action', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedOutAuthSessionNotifier.new),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            StaticTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await _settleDashboard(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('today-summary-card')),
      220,
      scrollable: _todayDashboardScrollable(),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // AI bullets are collapsed by default — expand before asserting on text.
    final expandButton = find.text(l10n.todaySuggestionShowEvidence);
    await tester.scrollUntilVisible(
      expandButton,
      220,
      scrollable: _todayDashboardScrollable(),
    );
    await tester.tap(expandButton);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.todayBriefingSummaryPreviewHint), findsOneWidget);
    expect(find.text(l10n.todayBriefingSummaryGenerateAction), findsNothing);
  });

  testWidgets('Error state shows retry', (tester) async {
    _setMobileViewport(tester);
    final l10n = await AppLocalizations.delegate.load(const Locale('zh'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _EmptyActiveHealthEventNotifier.new,
          ),
          todayDashboardProvider.overrideWith(
            (ref) => Future<TodayDashboard>.error(Exception('test error')),
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(StateErrorView), findsOneWidget);
    expect(find.text(l10n.todayErrorTitle), findsOneWidget);
    expect(find.text(l10n.todayRetryAction), findsOneWidget);
  });

  testWidgets('Today observation section hides spinner while loading', (
    tester,
  ) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...compositionTestOverrides(),
          authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
          activeHealthEventProvider.overrideWith(
            _EmptyActiveHealthEventNotifier.new,
          ),
          todayRepositoryProvider.overrideWithValue(
            const MockTodayRepository(),
          ),
          todaySuggestionProvider.overrideWith(
            LoadingTodaySuggestionNotifier.new,
          ),
        ],
        child: const TestForuiApp(home: TodayPage()),
      ),
    );

    await _settleDashboard(tester);

    final observationCard = find.byKey(const Key('today-observation-card'));
    await tester.scrollUntilVisible(
      observationCard,
      220,
      scrollable: _todayDashboardScrollable(),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.descendant(
        of: observationCard,
        matching: find.byType(FCircularProgress),
      ),
      findsNothing,
    );
  });

  testWidgets('Pull-to-refresh renders RefreshIndicator', (tester) async {
    _setMobileViewport(tester);

    await tester.pumpWidget(_signedInTodayApp());
    await _settleDashboard(tester);

    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}

Widget _signedInTodayApp() {
  return ProviderScope(
    overrides: [
      ...compositionTestOverrides(),
      authSessionProvider.overrideWith(SignedInAuthSessionNotifier.new),
      activeHealthEventProvider.overrideWith(
        _EmptyActiveHealthEventNotifier.new,
      ),
      todayRepositoryProvider.overrideWithValue(const MockTodayRepository()),
      todaySuggestionProvider.overrideWith(StaticTodaySuggestionNotifier.new),
    ],
    child: const TestForuiApp(home: TodayPage()),
  );
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
  });
}

Future<void> _settleDashboard(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Finder _todayDashboardScrollable() {
  return find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;
}
