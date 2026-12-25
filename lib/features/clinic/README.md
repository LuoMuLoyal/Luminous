---
id: luminous-feature-clinic
type: module-design
title: 就诊摘要 clinic
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/clinic — 就诊摘要

一句话：生成去标识就诊摘要预览、PDF 下载与可撤销分享，并提供免登录分享页。

## 职责与边界

- 管：字段级预览、PDF 下载、创建/列出/撤销分享、公开 token 页。
- 不管：回顾 tab 洞察与事件详情（review）、导出任务状态（settings）。

## 对外契约

- 路由（presentation/routes.dart）：`/review/clinic-summary/:token`，由 `lib/app/router.dart` 注册；该前缀免登录。
- 导出：`presentation/providers/summary.dart`、`share.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：review 经 `lib/app/composition/clinic/actions.dart` 打开预览与分享管理。

## 不变量

- 备注字段默认不选；分享可撤销（`DELETE /api/v1/user/clinic/shares/{shareId}`）。
- 公开分享页只渲染摘要与 PDF 下载，不要求登录。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
