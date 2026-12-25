---
type: architecture-design
title: 路由 GoRouter
description: GoRouter 路由约定。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-16T00:00:00Z"
x-luminous-id: luminous-routing
x-luminous-owner: frontend
x-luminous-parent: /reference/architecture.md
---

# Routing (GoRouter)

本文件是 [Architecture](architecture.md) 拆分后的子文档。

相关子文档：
- [State Management](state-management.md)
- [Data Layer](data-layer.md)

## Routing (GoRouter)

Navigation uses `go_router` with a `StatefulShellRoute` for the five main tabs:

```
StatefulShellRoute (preserves tab state)
├── ShellBranch 0: /          → Today dashboard
├── ShellBranch 1: /record    → Record list
├── ShellBranch 2: /medicine  → Medicine workspace
├── ShellBranch 3: /review    → Review (回顾)
├── ShellBranch 4: /mine      → Mine/profile
└── ShellBranch 5: /assistant → Assistant (default hidden; optional special nav tab)
```

`navigatorContainerBuilder` returns `ShellTabBranchContainer`
(`lib/features/shell/presentation/tab_branch_container.dart`) instead of the default
`IndexedStack`, so switching tabs cross-fades. It keeps the `IndexedStack` semantics the rest
of the app relies on: every visited branch stays mounted, and only the active branch (plus any
branch still fading out) is onstage, so finders and tests see one tab's content. Locked in by
`test/shell/tab_branch_container_test.dart`.

**Tab roots use `NoTransitionPage` on purpose.** The branch cross-fade is the *only* animation
a tab switch gets. Adding a `CustomTransitionPage` there previously meant a second fade + scale
on the incoming branch the first time that branch was mounted; and a `tabFadePage` helper that
wrapped the tab roots in a `FadeThroughTransition` was measured (frame-by-frame, 2026-09-12) to
never play at all — go_router reuses a restored branch's Navigator instead of rebuilding it. See
[Motion Hierarchy](../explanation/motion-hierarchy.md) §5 for the full motion contract.

All create/detail/edit sub-pages are **top-level full-screen routes** (outside the shell), which
hides the bottom navigation bar and desktop sidebar. `/assistant` is the exception: it lives in a
shell branch with the other tabs, is hidden by default, and can be added as a special bottom-nav
item; when not shown in the nav, entering it hides shell chrome. 全量路由清单由 `lib/app/router.g.dart` 与
生成索引承接，本文件不复述逐路由清单。

### File Structure

Router entry lives in `lib/app/`; typed routes are declared per feature:

```
lib/app/
├── router.dart          # 公开路由前缀、redirect 守卫、shell branches + routes spread（Routes 常量在 core/router/ 并 re-export）
├── router_helpers.dart  # fadePage / slidePage / sidePanelPage 页面过渡
└── router.g.dart        # go_router_builder 生成的 typed routes（router.dart 的 part 文件）
```

各 feature 在 `presentation/routes.dart` 用 `@TypedGoRoute` 声明 typed routes，生成 `$appRoutes`
列表常量，由 `router.dart` 以 `...spread` 汇入（auth、clinic、record、medicine、safety、reminder、
dose、mine、settings、notification、assistant、scan、health_data、legal）。另有一条手写 `GoRoute`：
`/review/review/:eventId`。公开分享页 `/review/clinic-summary/:token` 由 clinic 的 typed route 注册。
风险检查 `/medicine/risk-check`、提醒 `/medicine/reminders/...`、打卡确认 `/medicine/dose-confirm`
仍挂在 `/medicine` 路径下，分别由 safety、reminder、dose 的 typed route 注册。

### Route Constants

Route path strings are centralized in `Routes` (`lib/core/router/app_routes.dart`, re-exported by
`lib/app/router.dart`) to avoid hardcoded strings across the codebase:

```dart
class Routes {
  static const home = '/';
  static const login = '/login';
  static const review = '/review';  // Fifth tab
  static const reviewClinicSummaryShared = '/review/clinic-summary/:token';
  static const reviewDetail = '/review/review/:eventId';
  // ... other routes
}
```

### Key Conventions

- Use `context.push()` for sub-page navigation (preserves tab state).
- Use `context.go()` for auth redirects and tab switching.
- Shell branches only model the five visible tabs; no hidden branches.
- Branches load on demand (a branch is built the first time its tab is opened). `preload: true`
  was tried and dropped to keep cold start light.
- Page transitions come from `lib/app/router_helpers.dart`
  (`slidePage` / `fadePage` / `sidePanelPage`) or `NoTransitionPage` for tab roots. **Exactly one
  layer owns a given visible motion** — do not stack a route transition, the branch container and
  a widget-level entrance animation on the same element; the opacity ramps multiply and the
  content's appearance is delayed. See [Motion Hierarchy](../explanation/motion-hierarchy.md).
- `foruiMaterialTheme().pageTransitionsTheme` is a fallback only: no current route consumes it,
  because every route supplies its own `pageBuilder`.
- 带路径参数的路由使用 `go_router_builder` 生成的 typed route class（如
  `XxxRoute(id: id).push(context)`），不手拼路径字符串。
- `AppBackButton` uses `context.pop()` when the route can pop, otherwise falls back to
  `Routes.home`.
- Dead routes must be removed from `Routes` immediately — there is no "placeholder" route
  constant.

### Public Preview Routes

The following routes are accessible without signing in so the app can be opened in preview mode:

- `/`, `/record`, `/medicine`, `/review`, `/mine` — the five shell tabs.
- `/settings`, `/assistant` — standalone pages that render their own sign-in prompts when needed.
- `/legal`, `/review/clinic-summary` — shared/legal content（列入 `_publicRoutePrefixes`）。
- `/medicine/detail/:source/:id` — 药品详情页（列入 `_publicRoutePrefixes`）：后端
  `GET /medicines/:id?source=` 为 `@Public`、页面仅对「加入药箱」做 auth 门控，未登录可浏览
  说明书；「加入药箱」未登录时走 `showAuthRequiredDialog`。
- `/mine/sync/failures` — 同步失败页（列入 `_publicRoutePrefixes`）：只展示本地待同步队列的
  诊断信息，不触达服务端数据；Mine 页在未登录预览态同样渲染失败横幅（`MineSyncFailedBanner`
  消费 `syncFailedCountProvider`），故点击后保持可直接查看，不重定向到 `/login`。
- 只读写本地状态的设置子页（列入 `_publicRoutePrefixes`）：`/settings/theme`、
  `/settings/language`、`/settings/accessibility`、`/settings/help`、`/settings/about`、
  `/settings/data-storage`、`/settings/more`（含 `/settings/more/feature-flags`）、
  `/settings/notifications`（含 `/sleep`、`/dnd`）、`/record/quick-entry-settings`（含 `/reorder`）。
  `/settings` 本身已公开并渲染这些入口行，把目标页留在守卫内只会让未登录用户点进去后静默
  跳 `/login`——语言/主题/字号/缓存这类偏好不依赖账号；通知偏好未登录时走
  `NotificationSettingsController` 的本地分支（不做远端同步），快速记录设置存在
  `SharedPreferences`。账号绑定的设置仍受守卫：`/profile`、`/account*`、`/settings/export`、
  `/settings/ai`（含 `/settings/ai/models` 与 `/settings/ai/models/add`，以及
  `/settings/ai/connectors`、`/settings/ai/skills`、`/settings/ai/plugins`、
  `/settings/ai/runners`、`/settings/ai/channels`）——这些入口行自身用
  `pushAuthRequiredRoute` 弹登录引导。

All other routes require an authenticated session. The redirect guard sends unauthenticated users
to `/login` only when they reach a non-public, non-auth route, and it redirects authenticated users
away from `/login`, `/register`, `/forgot-password`, `/reset-password`.

### Push Notification Navigation

JPush notification receive/open events are normalized by `lib/core/push/message_handler.dart`.
Both the default action and `extras.action = medicine_reminder` navigate to `/notifications`;
click events invalidate the notification unread-count provider before navigation. The root app
keeps `pushCoordinatorProvider` alive, and `bootstrap.dart` starts cold-start event handling only
after the auth session restore has completed so the protected notification route is evaluated with
the final session state.

`extras.action = ai_today_summary` routes to `/` (Today dashboard / home). Foreground receive
events of this type are exposed by `aiTodaySummaryPushEventsProvider`
(`lib/core/push/message_handler.dart`); `bootstrap.dart` listens and shows a tappable
`Toast.showWithAction`. Tapping the toast navigates to `/`.

### Record Quick-Entry Settings

- `/record/quick-entry-settings` hosts the dedicated quick-entry settings page.
- `/record/quick-entry-settings/reorder` hosts the focused manual ordering surface.
- Both are top-level Record feature routes generated from
  `lib/features/record/presentation/routes.dart`, so they hide shell chrome like other Record
  sub-pages and use the desktop side-panel transition on wide screens.

### Why GoRouter

See [ADR-0002: GoRouter Navigation](adr/0002-gorouter-navigation.md).

> [ADR-0006](adr/0006-local-persistence-drift.md) 审查备注：`lib/app/bootstrap.dart` 在
> `initState` postFrame 回调中调用 `ref.read(cacheCleanupProvider)`，触发数据保留期缓存清理。
> 此变更不影响路由结构、路由守卫或导航行为。

---
