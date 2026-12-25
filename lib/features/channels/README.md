---
id: luminous-feature-channels
type: module-design
title: IM 渠道 channels
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/channels — IM 渠道

一句话：管理 IM 渠道绑定、配对码、bot 凭证与主动出站消息。

## 职责与边界

- 管：渠道目录与绑定列表、详情配对、bot 启停与凭证、出站发送。
- 不管：推送通道与消息展示（notification）、本机 Runner（runners）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/channels`、`/settings/ai/channels/:id`，由 `lib/app/router.dart` 注册。
- 导出：`presentation/providers/list.dart`；仓库经 `presentation/providers/data_access.dart`。出站走生成的 `ChannelsApi.sendChannelMessage`。

## 不变量

- 密钥不回显，只暴露 `hasSecrets`。
- 出站必须走生成客户端，不手写 Dio。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation。
