---
id: luminous-feature-onboarding
type: module-design
title: 首次启动引导 onboarding
parent: luminous-architecture
status: active
owner: frontend
---

# lib/features/onboarding — 首次启动引导

首次启动时展示的分页引导。由 `introduction_screen` 承载翻页与进度点，内容只介绍产品体验：
可组合的个人智能体、记录与知识超图谱、带理由的建议和写入确认、界面与能力扩展。

## 职责与边界

- 管：首次启动引导页面；本地完成标记（`PrefKeys.onboardingCompleted`）；已登录用户回写
  health profile 的 `onboardingCompleted`；帮助页的重新查看入口。
- 不管：登录/注册引导（`auth`）；健康档案读写实现（`health_context`）；路由守卫与
  `initialLocation` 决策（`lib/app/router.dart`）；权限申请与资料收集。

## 对外契约

- 路由：`Routes.onboarding` = `/onboarding`（公开根路由，`presentation/routes.dart` 的
  `OnboardingRoute`）。首次启动由 `appRouterProvider` 的 `initialLocation` 指向它；帮助页
  `/settings/help` 提供重新查看入口。
- 导出：`presentation/providers/data_access.dart` 导出 `onboardingRepositoryProvider`；
  `domain/repositories/onboarding.dart` 定义 `OnboardingRepository`。
- 后端同步：`lib/app/composition/onboarding/onboarding_sync.dart` 的
  `onboardingBackendSyncProvider` 按当前会话回写 `onboardingCompleted`。

## 不变量

- 跳过与完成都写入本地标记并进入首页；本地写入失败只记日志，不阻塞离开。
- 已登录回写是 best-effort：失败只记日志，不影响本地完成与路由跳转。
- 引导不请求权限、不收集资料、不展示许可证；页面内容短、可跳过，并在帮助页可重新打开。
- 页面使用 Forui 主题 token 与系统字体缩放，适配安全区和深色模式；系统开启减少动态效果时
  关闭翻页动画。
- 测试锚点：`test/onboarding/onboarding_page_test.dart`。
