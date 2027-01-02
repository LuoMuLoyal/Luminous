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
  每日记录仓库、药品工作区仓库、回顾仓库组、我的仪表盘仓库、连接器/技能/运行器/通道仓库、健康上下文仓库、用药提醒与剂量日志仓库、布局与搜索仓库、通知收件箱仓库、法务文档仓库、记录仪表盘仓库、用户设置仓库、本地通知、图片压缩、宿主日志与 OCR 均经 builtin 插件服务提供。
- 清单 `contributes.services` 声明 plugin 提供的服务 id（要求 `service.provide` 权限覆盖），与代码中
  的 `PluginServiceToken` 对应；`components`、`tabs`、`routes`、`actions`、`settings`、`assets`、
  `skills`、`connectors`、`tools`、`rules`、`layouts` 同样走类型化契约。

## Profile 与 Bundle

- `plugins/bundles/*.json` 是有序插件行层，`plugins/profiles/*.json` 按顺序堆叠 bundle 并追加 patch
  （`enabled` 覆盖、`remove`、挂载）；解析结果在空行表上逐层覆盖，默认 profile 与官方清单默认值一致。
- 用户选择的 profile 持久化到 KV；profile 改变会重算插件列表并驱动运行时激活/撤销。用户对单个插件的
  安装开关优先级更高。

## 外部插件包

- 外部插件是 JSON 包（`plugin.json` 或 `{manifest, assets, executable}` 包装），导入时按
  `plugins/schemas/plugin.schema.json` 校验，并校验权限覆盖、保留官方 id、`declarative` + `removable`，
  支持内联文本资产（路径安全、sha256、A2UI `entry` 存在性）。安装、禁用、卸载记录持久化到 KV。
- 可执行包在 `executable` 段携带 `runtime: javascript`、`entrypoint`、`source` 与 Ed25519 签名字段
  （`signatureAlgorithm/keyId/value`）；安装前要求 `plugin.execute` 权限覆盖对应运行时，并用
  `LUMINOUS_PLUGIN_TRUST_KEYS` 配置的 `keyId:base64PublicKey` 信任表校验签名。未配置信任键、未知签名、
  签名不匹配、缺失权限或运行时拒绝都会失败关闭且不保存安装记录。
- 可执行插件启用时创建隔离 QuickJS 会话，禁用/卸载时关闭会话；应用启动会恢复已启用可执行插件的
  会话。运行时通过 `invokeExecutable` 以 JSON 字符串调用插件导出的函数。
- 可执行插件声明的 `contributes.actions` 在宿主没有 builtin handler 时由 `pluginActionHandlerProvider`
  派发到插件的 `onAction` 导出，payload 为 `{action, arguments}` JSON；插件禁用后 handler 立即失效。
- 受控能力注入：加载器注册 `globalThis.lumenHost.call(capability, method, payloadJson)` 受控桥；
  只有 manifest 声明 `plugin.capability` 对应资源的能力才会注入（如 `storage.kv`、`core.logger`）。
  `storage.kv` 的键自动隔离到 `plugin.<pluginId>.exec.<key>`，所有参数/返回值只走 JSON 字符串，
  未授权能力、非法键或未知方法立即失败。
- 插件设置页提供 profile 选择、插件包导入与外部插件卸载入口。

## 可执行插件边界（隔离加载器）

- 宿主不加载第三方 Dart、Flutter Widget 或原生二进制代码；builtin 插件代码必须随应用构建提交并
  编译进包体，清单只声明其贡献。
- 宿主通过 `luminous.plugins-core` 提供 `plugins.executable_loader` 服务（`ExecutablePluginLoader`）。
  当前实现 `JsExecutablePluginLoader` 使用 `jsf`（QuickJS）为每个插件创建独立脚本运行时：
  - 插件源码必须定义 `globalThis.lumenPlugin.<entrypoint>(inputJson)`，调用只跨越 JSON 字符串边界；
  - 不向插件暴露 fetch、ES module、文件系统或宿主回调；每次调用可配置堆/栈/回调/壁钟超时上限；
  - 插件禁用/卸载时关闭运行时；加载失败或初始化抛错时销毁运行时并返回拒绝结果；
  - Web 端与未配置的 Wasm 运行时一律失败关闭（同源浏览器脚本不构成不可信代码沙箱）。
- 外部 JSON 包的 manifest 仍必须是 declarative 数据（A2UI、页面路由、tab、动作声明、设置项、内联文本
  资产）；`ExternalPluginPackageCodec` 拒绝非 declarative kind、未知包装段与可执行资产扩展名。可执行
  代码只能通过签名 `executable` 段进入隔离运行时，且 Web 端与未配置信任键的宿主失败关闭；当前没有
  社区市场或托管签名服务。
- server 插件只提供 Lucent 侧 `tools` 元数据，由宿主已编译的处理器派发；来源与许可记录见仓库
  `THIRD_PARTY_NOTICES.md` 与各插件清单。
