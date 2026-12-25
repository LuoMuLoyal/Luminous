---
id: luminous-feature-cycle
type: module-design
title: 周期 cycle
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/cycle — 周期事件

一句话：周期事件读写、阶段推导与 record 表面上的周期组件。

## 职责与边界

- 管：`/api/v1/cycle` 的 cache-first 读写、周期日历/症状/流量/阶段卡、周期事件编辑。
- 不管：日常记录录入与时间线（record）。

## 对外契约

- 无独立路由；组件经 `presentation/components/catalog.dart` 注册，由 `lib/app/composition/components/registry.dart` 装配。
- 导出：`presentation/providers/cycle.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：record 表面仍把周期组件 id 列在 owned 里。

## 不变量

- 阶段卡只从实际周期事件本地推导，无实际经期事件时隐藏。
- 瞬时写失败入队 `health_cycle`，由 `SyncWorker` 重放。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
