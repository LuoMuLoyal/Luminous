---
id: luminous-feature-runners
type: module-design
title: 本机 Runner runners
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/runners — 本机 Runner

一句话：管理已配对的本机 Runner，包括在线状态、能力档位、记忆与工作区偏好，以及远程目录浏览。

## 职责与边界

- 管：Runner 列表与详情、配对状态、tier / capabilities、memoryMode / workspacePack、工作区 `dir.list` 与 `file.fetch`。
- 不管：助手对话里的工具审批卡片（assistant）、渠道配对（channels）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/runners`、`/settings/ai/runners/:id`、`/settings/ai/runners/:id/files`，由 `lib/app/router.dart` 注册。
- 导出：`presentation/providers/list.dart`、`detail.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：assistant 提案确认读取 `runnersRepositoryProvider`。

## 不变量

- 工作区浏览走远程 `dir.list`，不读本机磁盘。
- 设置行只展示本地化能力名，不展示 `system.run` 这类 wire id。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
