---
id: luminous-feature-reminder
type: module-design
title: 用药提醒 reminder
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/reminder — 用药提醒

一句话：服药提醒的增删改、本地通知调度与日历导出。

## 职责与边界

- 管：提醒 CRUD、组 upsert、投递回执、本地通知 planner/coordinator、日历单向导出。
- 不管：药箱本体（health_context / medicine）、打卡写入（dose）。

## 对外契约

- 路由（presentation/routes.dart）：`/medicine/reminders/new`、`/medicine/reminders/:medicineId`、`/medicine/reminders/:medicineId/edit`。
- 导出：`presentation/providers/reminders.dart`、`notification_coordinator.dart`、`delivery_reporter.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：today 读提醒 domain；bootstrap 启动通知同步与回执。

## 不变量

- 本地提醒 payload 必带 `action: medicine_reminder`、`reminderId/date/time` 与 `currentMedicineId`。
- 通知 id 由 `reminderId@时刻` 稳定派生；resync 先取消旧通知再重排。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
