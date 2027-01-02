---
type: architecture-design
title: 插件架构与边界
description: 对照 DeepSeek Harness/Cordis 的插件内核、清单贡献、profile/bundle 与可执行插件边界。
status: stable
generated:
  by: "team:frontend"
  at: "2027-01-02T00:00:00Z"
x-luminous-id: luminous-plugin-architecture
x-luminous-owner: frontend
x-luminous-parent: /reference/architecture.md
---

# Plugins 与边界

Luminous 的插件体系按照「一切皆插件」组织扩展面：内核负责可撤销生命周期，清单是能力事实源，内置
feature 以 builtin 插件模块接入，声明式插件以数据驱动 UI 与能力。

## 内核（对照 DeepSeek Harness / Cordis）

- `lib/core/plugins/runtime.dart` 提供 `PluginContext`、`PluginEffectScope`、`PluginServiceToken`、
  `PluginEventToken`、懒服务 `provideLazy`，以及失败回滚、依赖激活、逆序卸载与生命周期事件。
- 服务按 token 注册/替换，卸载恢复上一个 provider（或无 provider）；宿主能力如存储、数据库、
  鉴权会话、网络客户端工厂、离线同步、安全规则仓库、模型/助手仓库、产品事件、今日聚合仓库、
  每日记录仓库、药品工作区仓库、回顾仓库组、我的仪表盘仓库、通知收件箱仓库、法务文档仓库、记录仪表盘仓库、用户设置仓库、本地通知、图片压缩、宿主日志与 OCR 均经 builtin 插件服务提供。
- 清单 `contributes.services` 声明 plugin 提供的服务 id（要求 `service.provide` 权限覆盖），与代码中
  的 `PluginServiceToken` 对应；`components`、`tabs`、`routes`、`actions`、`settings`、`assets`、
  `skills`、`connectors`、`tools`、`rules`、`layouts` 同样走类型化契约。

## Profile 与 Bundle

- `plugins/bundles/*.json` 是有序插件行层，`plugins/profiles/*.json` 按顺序堆叠 bundle 并追加 patch
  （`enabled` 覆盖、`remove`、挂载）；解析结果在空行表上逐层覆盖，默认 profile 与官方清单默认值一致。
- 用户选择的 profile 持久化到 KV；profile 改变会重算插件列表并驱动运行时激活/撤销。用户对单个插件的
  安装开关优先级更高。

## 外部插件包

- 外部插件是 JSON 声明式包（`plugin.json` 或 `{manifest, assets}` 包装），导入时按
  `plugins/schemas/plugin.schema.json` 校验，并校验权限覆盖、保留官方 id、`declarative` + `removable`，
  支持内联文本资产（路径安全、sha256、A2UI `entry` 存在性）。安装、禁用、卸载记录持久化到 KV。
- 插件设置页提供 profile 选择、插件包导入与外部插件卸载入口。

## 明确边界：不动态加载可执行代码

- 宿主不下载、不解释、不加载第三方 Dart、Flutter Widget 或原生二进制代码；builtin 插件代码必须随
  应用构建提交并编译进包体，清单只声明其贡献。
- 外部插件只支持声明式数据（A2UI、页面路由、tab、动作声明、设置项、内联文本资产）。需要新原生能力
  时必须发布新的宿主版本并在 builtin 插件模块中实现，再通过清单暴露。
- server 插件只提供 Lucent 侧 `tools` 元数据，由宿主已编译的处理器派发；当前没有社区市场、签名分发
  或运行时沙箱。来源与许可记录见仓库 `THIRD_PARTY_NOTICES.md` 与各插件清单。
