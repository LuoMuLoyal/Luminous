---
id: luminous-feature-meds
type: module-design
title: 库存 meds
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/meds — 个人用药库存

一句话：个人药品库存、减量计划与服药历史组件。

## 职责与边界

- 管：`/api/v1/meds/*` 的 cache-first 读写、库存卡、泡罩板、减量时间线、服药历史日历。
- 不管：药箱目录与药品详情（medicine）、提醒（reminder）、打卡（dose）。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 导出：`presentation/providers/meds.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：record 表面仍把用药组件 id 列在 owned 里；review 目录读库存 provider。

## 不变量

- 瞬时写失败入队 `health_med`，由 `SyncWorker` 重放。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
