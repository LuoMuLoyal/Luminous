---
id: luminous-feature-safety
type: module-design
title: 用药安全 safety
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/safety — 用药安全

一句话：风险检查、安全提示与药理关系图。

## 职责与边界

- 管：风险检查记录与预检、安全提示、药理关系图查询与展示。
- 不管：药箱工作台与药品详情（medicine）、提醒（reminder）、打卡（dose）。

## 对外契约

- 路由（presentation/routes.dart）：`/medicine/risk-check`，由 `lib/app/router.dart` 注册。
- 导出：`presentation/providers/check.dart`、`tips.dart`、`graph.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：search 加药预检经 `lib/app/composition/medicine/risk_check.dart`；medicine 安全引擎读风险记录 provider。

## 不变量

- 风险检查失败立即进入错误态，不走默认退避重试。
- 关系图不可回答时显式降级，不把知识缺口显示成「无风险」。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
