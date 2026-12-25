---
id: luminous-feature-plan
type: module-design
title: 餐单 plan
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/plan — 餐单计划

一句话：餐单计划读写与 record 表面上的计划摘要组件。

## 职责与边界

- 管：`/api/v1/plans` 的 cache-first 读写、计划编辑与 `meal.plan_summary`。
- 不管：餐食记录与餐食分析（record）、宏量营养与饮水组件（record 的 meal-kit 其余部分）。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 导出：`presentation/providers/plan.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：record 表面仍把 `meal.plan_summary` 列在 owned 里。

## 不变量

- 无活跃计划时组件隐藏，不伪造默认计划。
- 瞬时写失败入队 `health_plan`，由 `SyncWorker` 重放。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
