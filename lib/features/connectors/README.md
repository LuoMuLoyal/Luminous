---
id: luminous-feature-connectors
type: module-design
title: 连接器 connectors
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/connectors — MCP 连接器

一句话：管理用户安装的 MCP 连接器，包括目录安装、远程 URL、mcpServers 导入、启停、工具白/黑名单、probe 与 OAuth 粘贴码。

## 职责与边界

- 管：连接器目录与已安装列表、远程添加、JSON / 文件导入、启停、工具刷新与开关、probe、OAuth 启动与粘贴授权码、卸载。
- 不管：助手对话与工具调用（assistant）、技能包（skills）、插件贡献同步（plugins）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/connectors`、`/settings/ai/connectors/:id`，由 `lib/app/router.dart` 注册；设置隐私区提供入口。
- 导出：`presentation/providers/list.dart`、`detail.dart`；仓库经 `presentation/providers/data_access.dart`。
- 被依赖：plugins 启用连接器预设时读 `connectorsListProvider` 与 `ConnectorsRepository`；assistant 能力面板跳转 `Routes.settingsConnectors`。

## 不变量

- 连接器 OAuth 走系统浏览器 + 粘贴授权码；callbackUri 用 loopback `http://127.0.0.1:8765/oauth/connector`。
- 列表与详情变更后失效 `connectorsListProvider`，不在本地伪造安装结果。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / 普通 presentation；跨 feature 读走对方 `domain/` 或 `presentation/providers/`。
