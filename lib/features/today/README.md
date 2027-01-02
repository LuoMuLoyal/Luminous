---
id: luminous-feature-today
type: module-design
title: 今日看板 today
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/today — 今日看板

## Summary

today 是五 tab shell 的第一个 tab（`Routes.home`，即 `/`，也是 `initialLocation`），承担今日行动面板：聚合问候、主次建议卡、AI 摘要、健康观察和快捷入口。它不持有领域数据，通过其他 feature 的 domain/repository 与共享 provider 组装 `TodayDashboard` 和建议流。UI 行为以代码与测试为准，本 README 说明结构与聚合模式。

## 目录结构

- `application/usecases/` — `quick_entry_water.dart`（一键饮水：复用 record 的 `WaterQuickEntryFlow` / `QuickEntryUndoService`，保留撤销语义）、`skip_dose.dart`（`SkipDoseUseCase`：调 medicine 的 `DoseLogRepository.mark(skipped)` 并发 `DataChangeTopic.doseLogs`）。
- `data/` — `datasources/`：`suggestion_remote.dart`（`TodaySuggestionRemoteDataSource`：建议 bundle / 反馈 / AI 解释 / 历史）、`ai_remote.dart`（`TodayAiRemoteDataSource`：今日 AI 分析读/刷新/SSE 生成流）；`providers/`：`today_suggestion.dart`（`todayRepositoryProvider` 装配聚合仓库）、`suggestion.dart`（dataSource / `suggestionRepositoryProvider` / `suggestionHistoryProvider`，被 review 的周期建议历史组件（`history.suggestion`）消费）；`repositories/`：`lucent.dart`（`LucentTodayRepository`：聚合构建 `TodayDashboard`）、`lucent_ai.dart`（`LucentTodayAiRepository` + AI 相关 provider）；`utils/`：`suggestion_json_codec.dart`（建议 bundle 的本地缓存序列化）。
- `domain/` — `entities/`：`dashboard.dart`（`TodayDashboard` + 全部子模型与枚举）、`suggestion.dart`（`TodaySuggestionBundle` / 卡片 / 证据 / 反馈 / 历史）、`ai_analysis.dart`（`TodayAiAnalysis` + 物化状态 + 卡片状态机）；`repositories/`：`dashboard.dart`（`TodayRepository`）、`suggestion.dart`（`SuggestionRepository`）、`ai.dart`（`TodayAiRepository`）。
- `presentation/components/catalog.dart` — 本 feature 作为**可组合表面**的组件注册：8 个组件适配器（`auth.preview_banner` / `daily.greeting` / `suggestion.primary` / `suggestion.secondary` / `summary.metrics` / `health_event.active` / `observation.metrics` / `quick_action.strip`）。可挂载清单、表面归属与默认布局来自插件清单贡献（`luminous.today-core`），移动端页面不再罗列 section，只渲染表面布局；新增/重排组件不触碰 `pages/`。
- `presentation/` — `pages/page.dart`（`TodayPage`：状态分流 + 桌面/移动壳选择 + 下拉刷新）；`providers/`：`dashboard.dart`（`todayDashboardProvider`）、`suggestion.dart`（`todaySuggestionProvider` AsyncNotifier + `suggestionExplanationProvider`）、`ai_analysis.dart`（`todayAiAnalysisControllerProvider`）、`user_timezone.dart`（`readUserTimezone`，medicine 的日历导出也读它）、`surface.dart`（`todaySurfaceDashboardProvider` / `todaySurfacePreviewProvider`：组件自取数据，页面不再向下传切片）；`widgets/`：`views/`（`dashboard_view.dart`、`desktop_dashboard.dart`、`mobile_dashboard.dart`（移动端 = 顶栏 + 下拉刷新 + `ComponentHostSliver`）、`desktop_dashboard.dart`（桌面端 = 顶栏 + 下拉刷新 + `ComponentHostGridSliver`，多列）、`health_event_section.dart`、`skeleton_view.dart`）、`sections/`（suggestion / suggestion_primary_card / suggestion_interactive / suggestion_state_views / summary / observation / quick_actions）、`shared/`（section / top_bar / card_style / components / view_models / suggestion_icon_mapping）。

## Dashboard 聚合模式

**数据来源**：`DataChangeBus`（跨 feature 变更广播）+ 各 feature 的 repository/provider；三个数据 provider 各自独立、互不阻塞：

- `todayDashboardProvider`（keepAlive）— `ref.watch(dataChangeVersionProvider(...))` 监听 6 个 topic（dailyRecords / currentMedicines / doseLogs / medicineReminders / userSettings / healthEvents），任一变更自动重建；`authGuarded`，未登录返回 `TodayDashboard.signedOut()`。
- `todaySuggestionProvider`（AsyncNotifier）— cache-first + 后台刷新 + 300ms debounce 监听 `dataChangeBusProvider`；dismiss 本地排除、feedback 提交后静默重拉；pending/stale/failed 时 `_preservePreviousContent` 保留旧卡。
- `todayAiAnalysisControllerProvider` — 物化读模型（empty/pending/ready/stale/failed），`403 → disabled`，尊重 `userSettingsControllerProvider.aiSummariesEnabled` 开关。领域实体与仓库保留可空 `retryAfterSeconds`；当读者处于 `pending` 且服务端返回该值时，按该延迟做有界（上限 8 次）、可取消的**只读** `read` 跟进，不调用 `refresh`/`generate`；有结果或到终态/上限即停，无 `retryAfterSeconds` 时不轮询。timer 在 dispose、登出、`onCancel`（页面不再监听）与 paused 时取消，resumed 时重新对齐服务端读取；并发 resume 合并、同一时刻不堆积请求。持久化读回按 `sourceVersion` / `computedVersion` / `computedAt` / `materializationStatus` 判断是否更新，失败保留上一卡片与状态；跨午夜时丢弃昨日的 pending 补读，不写进今天卡片。推送到达/打开只 invalidate 重新读取分析，不触发写请求。

**聚合仓库** `LucentTodayRepository._buildDashboard()`：health_context 快照 → 当前用药列表 → daily record 摘要（water 汇总 / vital 读数 / sleep / mood）→ dose logs（已完成药品集合）→ reminders（今日排程分母 `_todayScheduledMedicineIds`、下一提醒）→ settings（水目标）→ notification（未读）。**已知上游失败按 section 降级**为 `TodayObservedMetricState.degraded`，不整页报错。

**视图聚合** `dashboard_view.dart`：`TodayDashboardView` 按 `Breakpoints.desktop` 分流，但两端渲染的是**同一份表面布局**——移动端走 `ComponentHostSliver`（单列），桌面端走 `ComponentHostGridSliver`（多列，见 `lib/core/composition/responsive/`）。桌面端 7:5 手写双栏已移除；以前桌面端根本不含 `health_event.active`，现在与移动端一致。section 顺序 = 问候语 → PrimarySuggestion → SecondarySuggestions → Summary → HealthEvent → Observation → QuickActions；`SkeletonScope` 包裹加载态，`TodaySkeletonView` 按真实 section 顺序镜像骨架屏。

## 跨 feature 依赖（出边）

- **health_context** — `snapshot.dart` entity + `healthContextSnapshotProvider`（聚合构建用药概览；health event 的当前用药选项）。
- **medicine** — `dose_log.dart` / `reminder.dart` entity + 各自 repository（`doseLogRepositoryProvider` / `reminderRepositoryProvider`）。
- **record** — `record.dart` entity + `dailyRecordRepositoryProvider` / `dailyRecordListForDateProvider`（摘要数据、health event 原因记录选项）；quick entry 复用 record 的 use case。
- **health_event** — `activeHealthEventProvider` + start/check-in/end 三个 sheet（今日页内的活动事件区块）。
- **settings** — `userSettingsRepositoryProvider`（水目标）+ `userSettingsControllerProvider`（AI 摘要开关）。
- **notification** — `notificationRepositoryProvider`（未读徽标）。
- **shell** — `DesktopTabShell` / `ShellDeferredContent`（桌面壳；today 自带 `TodayTopBar`（标题 + 助手/通知入口），`showHeader: false` 避免双标题）。

**入边依赖**：review（`suggestionHistoryProvider` + suggestion entity）、`core/push/message_handler.dart`（推送路由到 `/` 并触发 AI 摘要刷新）、`lib/app/router.dart`（tab 路由）。今日页内的健康事件区块是今日页**唯一**直接操作其他 feature 状态的区域，事件创建/结束/check-in 后由 `DataChangeTopic.healthEvents` 驱动两个数据 provider 自动刷新。

## 与 shell 五 tab 的关系

五 tab：today / record / medicine / review（旧名 report，tab key 保留 `shell-tab-report` 兼容）/ mine，位于 `StatefulShellRoute.indexedStack`。today 是第 0 个 branch、`initialLocation`；未登录可预览（`isPreview` 模式显示 `SignInHintBanner`，`todayDashboardProvider` 返回 signed-out 占位数据）。
