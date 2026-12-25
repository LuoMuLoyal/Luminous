---
id: luminous-feature-labs
type: module-design
title: 化验 labs
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/labs — 化验报告

一句话：化验报告读写、趋势与 record 表面上的化验组件。

## 职责与边界

- 管：`/api/v1/labs` 与 `/api/v1/labs/trends` 的 cache-first 读写、化验编辑与详情 sheet、`lab.*` / `records.document_row` / `timeline.documents` / `vitals.trend_chart` 组件。
- 不管：日常记录录入与时间线（record）、体重趋势卡（record 的 `vitals.weight_trend`）。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 导出：`presentation/providers/labs.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：record 表面仍把化验组件 id 列在 owned 里，用户可以把这些卡片加到记录页。

## 不变量

- 瞬时写失败入队 `health_lab`，由 `SyncWorker` 重放。
- 未知化验指标不假装成心率等生命体征。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
