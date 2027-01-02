import 'package:go_router/go_router.dart';
import 'package:luminous/app/composition/plugins/plugin_route_page.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/core/auth/session_provider.dart';
import 'package:luminous/core/l10n/context_l10n.dart';
import 'package:luminous/core/router/app_routes.dart';
import 'package:luminous/core/widgets/common/feedback/route_not_found.dart';
import 'package:luminous/features/assistant/presentation/pages/page.dart'
    as assistant_page;
import 'package:luminous/features/auth/presentation/routes.dart' as auth_routes;
import 'package:luminous/features/channels/presentation/routes.dart'
    as channels_routes;
import 'package:luminous/features/clinic/presentation/routes.dart'
    as clinic_routes;
import 'package:luminous/features/connectors/presentation/routes.dart'
    as connectors_routes;
import 'package:luminous/features/customizer/presentation/routes.dart'
    as customizer_routes;
import 'package:luminous/features/dose/presentation/routes.dart' as dose_routes;
import 'package:luminous/features/health_data/presentation/routes.dart'
    as health_data_routes;
import 'package:luminous/features/legal/presentation/routes.dart'
    as legal_routes;
import 'package:luminous/features/medicine/presentation/pages/page.dart';
import 'package:luminous/features/medicine/presentation/routes.dart'
    as medicine_routes;
import 'package:luminous/features/mine/presentation/pages/page.dart';
import 'package:luminous/features/mine/presentation/routes.dart' as mine_routes;
import 'package:luminous/features/models/presentation/routes.dart'
    as models_routes;
import 'package:luminous/features/notification/presentation/routes.dart'
    as notification_routes;
import 'package:luminous/features/onboarding/presentation/providers/data_access.dart';
import 'package:luminous/features/onboarding/presentation/routes.dart'
    as onboarding_routes;
import 'package:luminous/features/plugins/presentation/providers/contributions.dart';
import 'package:luminous/features/plugins/presentation/routes.dart'
    as plugins_routes;
import 'package:luminous/features/record/presentation/pages/page.dart';
import 'package:luminous/features/record/presentation/routes.dart'
    as record_routes;
import 'package:luminous/features/reminder/presentation/routes.dart'
    as reminder_routes;
import 'package:luminous/features/review/presentation/pages/detail.dart';
import 'package:luminous/features/review/presentation/pages/page.dart';
import 'package:luminous/features/runners/presentation/routes.dart'
    as runners_routes;
import 'package:luminous/features/safety/presentation/routes.dart'
    as safety_routes;
import 'package:luminous/features/scan/presentation/routes.dart' as scan_routes;
import 'package:luminous/features/search/presentation/providers/search_routes.dart'
    as search_routes;
import 'package:luminous/features/settings/presentation/routes.dart'
    as settings_routes;
import 'package:luminous/features/shell/presentation/page.dart';
import 'package:luminous/features/shell/presentation/routes.dart'
    as shell_routes;
import 'package:luminous/features/shell/presentation/tab_branch_container.dart';
import 'package:luminous/features/skills/presentation/routes.dart'
    as skills_routes;
import 'package:luminous/features/today/presentation/pages/page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

// 路径常量表 `Routes` 住在 `lib/core/router/routes.dart`（core 与各 feature 都
// 引用它，定义在组合根里会让 `core → app` 成环）。这里 re-export 保持既有
// `import 'package:luminous/app/router.dart'` 的调用点不变。
export 'package:luminous/core/router/app_routes.dart' show Routes;

part 'router.g.dart';

/// Route prefixes that are publicly accessible without authentication.
///
/// Auth routes (`/login`, `/register`, `/forgot-password`) are handled
/// separately in the redirect guard. Add new public route prefixes here
/// when introducing pages that should be viewable while signed out
/// (e.g. shared clinic summaries, legal documents).
const _publicRoutePrefixes = <String>[
  '/legal',
  '/medicine/detail',
  '/review/clinic-summary',
  // 同步失败页只展示本地待同步队列的诊断信息，不触达服务端数据；Mine
  // 页在未登录预览态也会渲染失败横幅，保持点击后可直接查看（与改造前
  // 的详情对话框行为一致）。
  Routes.mineSyncFailures,
  // 只读写本地状态的设置子页。`/settings` 本身已是公开路由并渲染这些
  // 入口，把目标页留在守卫内只会让未登录用户点进去后静默跳 /login——
  // 语言、主题、字号、缓存这类偏好从来不需要账号。通知偏好未登录时
  // `NotificationSettingsController` 走本地分支（不做远端同步），快速
  // 记录设置存在 SharedPreferences（`/settings/more` 前缀同时覆盖
  // feature-flags）。账号绑定的设置仍留在守卫内：`/profile`、`/account*`、
  // `/settings/export`、`/settings/ai`，其中后两者的入口行本身用
  // `pushAuthRequiredRoute` 弹登录引导。
  Routes.settingsTheme,
  Routes.settingsLanguage,
  Routes.settingsAccessibility,
  Routes.settingsHelp,
  Routes.settingsAbout,
  Routes.settingsDataStorage,
  Routes.settingsMore,
  Routes.settingsNotifications,
  Routes.recordQuickEntrySettings,
  // 编排页只读写本地布局（KV），不触达服务端数据：未登录用户也可以调整
  // 自己的预览页布局，登录后落到账号上的是同一份布局。
  Routes.customize,
];

/// 该 location 是否允许未登录访问。
///
/// 由 redirect 守卫使用；同时对外暴露给路由守卫测试，使「哪些入口属于
/// 公开面」可以被断言，而不必在测试里把每个页面都 pump 一遍。
@visibleForTesting
bool isPublicLocation(
  String location, {
  Iterable<String> extraPublicPrefixes = const [],
}) =>
    _publicRoutePrefixes.any((prefix) => location.startsWith(prefix)) ||
    extraPublicPrefixes.any(location.startsWith) ||
    _publicRootRoutes.contains(location);

/// Top-level routes that can be visited while signed out so the user can
/// preview the app before deciding to sign in.
///
/// These include the five main shell tabs plus standalone pages that already
/// render their own sign-in prompts when needed. Any other route requires
/// authentication.
const _publicRootRoutes = <String>[
  Routes.onboarding,
  Routes.home,
  Routes.record,
  Routes.medicine,
  Routes.review,
  Routes.mine,
  Routes.settings,
  Routes.assistant,
];

/// The main application router.
///
/// The five main tabs live inside a [StatefulShellRoute] whose custom
/// `navigatorContainerBuilder` ([ShellTabBranchContainer]) keeps the desktop
/// sidebar / mobile bottom navigation visible and cross-fades the branches when
/// switching between tab roots.
///
/// All sub-pages are top-level full-screen routes (generated by
/// `go_router_builder`) so they hide the tab chrome and can be pushed
/// and popped naturally.
///
/// The `redirect` guard sends authenticated users away from auth pages and
/// requires authentication for any route that is not explicitly public.
/// Unauthenticated users can still browse the public preview routes (main
/// tabs, settings, assistant, etc.) and decide when to sign in.
/// Call `appRouterProvider`'s `refresh()` (e.g. from an auth session
/// listener) to re-evaluate the redirect after authentication state changes.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final pluginRoutes = ref.watch(pluginRoutesProvider);
  final publicPluginPrefixes = [
    for (final resolved in pluginRoutes)
      if (resolved.route.public) resolved.route.path,
  ];
  return GoRouter(
    // First launch opens the onboarding flow before any tab or auth prompt.
    initialLocation: ref.read(onboardingRepositoryProvider).isCompleted
        ? Routes.home
        : Routes.onboarding,
    // Starts a Sentry route transaction per navigation; dio requests then
    // become child spans carrying the same traceId (Sentry NavigatorObserver
    // is a no-op when Sentry is not initialized, e.g. in tests).
    observers: [SentryNavigatorObserver()],
    redirect: (context, state) {
      final session = ref.read(authSessionProvider);

      // Don't redirect while session is being restored (prevents flicker).
      if (session.isRestoring) return null;

      final location = state.matchedLocation;
      final isAuthRoute =
          location.startsWith('/login') ||
          location.startsWith('/register') ||
          location.startsWith('/forgot-password');
      final isPublicRoute = isPublicLocation(
        location,
        extraPublicPrefixes: publicPluginPrefixes,
      );

      // Public routes (including the main shell tabs) are accessible without
      // signing in so the app opens in preview mode. All other routes require
      // authentication.
      if (!session.isAuthenticated && !isAuthRoute && !isPublicRoute) {
        return Routes.login;
      }
      // Authenticated users have no reason to stay on auth pages.
      if (session.isAuthenticated && isAuthRoute) {
        return Routes.home;
      }
      return null;
    },
    // 未知 location(例如服务端下发的深链)不再渲染 go_router 默认的
    // "Page Not Found + GoException" 原屏,而是给一个可返回的页面。
    errorBuilder: (context, state) => RouteNotFoundPage(
      location: state.uri.toString(),
      onGoHome: (context) => context.go(Routes.home),
    ),
    routes: [
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            ShellPage(navigationShell: navigationShell),
        // Custom branch container: M3 fade-through when switching tabs
        // (incoming branch fades in + scales up, outgoing fades out), while
        // keeping IndexedStack semantics (branches stay mounted, non-current
        // branches stay offstage for finders/tests). See
        // ShellTabBranchContainer for details.
        navigatorContainerBuilder: (context, navigationShell, children) =>
            ShellTabBranchContainer(
              navigationShell: navigationShell,
              children: children,
            ),
        // Branches load on demand: a branch is built the first time its tab is
        // opened and stays mounted afterwards, so only that first switch pays the
        // tab's widget-tree build. `preload: true` on the branches removes that
        // first-switch cost but builds all five tab trees during startup — tried
        // and deliberately dropped in favour of a lighter cold start.
        // Tab roots use `NoTransitionPage` on purpose: the branch switch is
        // animated by `ShellTabBranchContainer` alone. A `CustomTransitionPage`
        // here was measured never to play on a tab switch (2026-09-12,
        // frame-by-frame probe) — the branch's first mount is added at full
        // opacity and a restored branch reuses its Navigator — so it was dead
        // configuration that still read as if it owned the tab transition.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const TodayPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.record,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const RecordPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.medicine,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const MedicinePage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.review,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const ReviewPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mine,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const MinePage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.assistant,
                pageBuilder: (context, state) {
                  final prompt = state.uri.queryParameters['prompt']?.trim();
                  return NoTransitionPage(
                    key: state.pageKey,
                    child: assistant_page.AssistantPage(
                      initialPrompt: prompt == null || prompt.isEmpty
                          ? null
                          : prompt,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      // -- full-screen routes (hide tab chrome) --
      // Generated by go_router_builder from each feature's presentation/routes.dart
      ...auth_routes.$appRoutes,
      // `/customize/nav` is static and must win over `/customize/:surface`.
      ...shell_routes.$appRoutes,
      ...customizer_routes.$appRoutes,
      ...record_routes.$appRoutes,
      ...medicine_routes.$appRoutes,
      ...safety_routes.$appRoutes,
      ...reminder_routes.$appRoutes,
      ...dose_routes.$appRoutes,
      ...search_routes.$appRoutes,
      ...mine_routes.$appRoutes,
      ...settings_routes.$appRoutes,
      ...connectors_routes.$appRoutes,
      ...skills_routes.$appRoutes,
      ...plugins_routes.$appRoutes,
      ...runners_routes.$appRoutes,
      ...channels_routes.$appRoutes,
      ...models_routes.$appRoutes,
      ...notification_routes.$appRoutes,
      ...onboarding_routes.$appRoutes,
      ...scan_routes.$appRoutes,
      ...health_data_routes.$appRoutes,
      ...legal_routes.$appRoutes,
      // -- public shared clinic summary (deep link, no auth required) --
      ...clinic_routes.$appRoutes,
      // -- event review detail page (history row tap, requires auth) --
      GoRoute(
        path: Routes.reviewDetail,
        pageBuilder: (context, state) {
          final eventId = state.pathParameters['eventId'];
          if (eventId == null) {
            return slidePage(
              key: state.pageKey,
              child: Scaffold(
                body: Center(
                  child: Text(context.l10n.commonInvalidLinkMissingEventId),
                ),
              ),
            );
          }
          return slidePage(
            key: state.pageKey,
            child: ReviewDetailPage(eventId: eventId),
          );
        },
      ),
      // -- plugin-contributed routes (registered from enabled manifests) --
      for (final resolved in pluginRoutes)
        GoRoute(
          path: resolved.route.path,
          name: resolved.route.id,
          pageBuilder: (context, state) => slidePage(
            key: state.pageKey,
            child: PluginRoutePage(resolved: resolved),
          ),
        ),
    ],
  );
}
