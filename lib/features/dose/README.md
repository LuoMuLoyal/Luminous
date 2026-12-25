---
id: luminous-feature-dose
type: module-design
title: 服药打卡 dose
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/dose — 服药打卡

一句话：剂量日志读写、到期槽统计与提醒点击后的打卡确认。

## 职责与边界

- 管：dose log cache-first 读写、离线入队、slot stats、确认页 `/medicine/dose-confirm`、纯领域排程端口。
- 不管：提醒计划（reminder）、药箱工作台（medicine）。

## 对外契约

- 路由（presentation/routes.dart）：`/medicine/dose-confirm`。
- 导出：`domain/repositories/log.dart`、`presentation/providers/data_access.dart`。
- 被依赖：today / record / medicine 经 dose 仓库打卡；sync 回放 dose log。

## 不变量

- Take/Skip 只对已排程槽位显示。
- 写失败仍入 pending-sync 队列，请求照常返回 Left。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
