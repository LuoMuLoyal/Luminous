---
id: luminous-feature-habit
type: module-design
title: 习惯 habit
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/habit — 习惯打卡

一句话：习惯读写、今日打卡与 record 表面上的进度环组件。

## 职责与边界

- 管：`/api/v1/habits` 与 `/api/v1/habits/checkins` 的 cache-first 读写、`habit.progress_ring`。
- 不管：日常记录录入与时间线（record）、饮水目标环等其余 health-kit 组件。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 导出：`presentation/providers/habits.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：record 表面仍把 `habit.progress_ring` 列在 owned 里。

## 不变量

- 无活跃习惯时组件隐藏，不伪造默认习惯。
- 瞬时写失败入队 `health_habit`，由 `SyncWorker` 重放。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
