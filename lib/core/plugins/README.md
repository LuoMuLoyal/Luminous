---
id: luminous-core-plugins
type: module-design
title: 插件内核 core/plugins
parent: luminous-architecture
status: active
owner: frontend
---

# lib/core/plugins — 可逆插件内核

把插件运行时放在 core 独立目录：它不依赖任何 feature，只提供 Cordis 风格的插件
激活模型——**服务、类型化事件、可撤销效果**。宿主 feature 模块和声明式插件清单都
通过同一套生命周期接入。

## 职责与边界

- 管：`runtime.dart` 的 `PluginRuntime` / `PluginContext` / `PluginEffectScope` /
  `PluginEventBus` 与 `syncHostPluginModules`；`bindings.dart` 的 tab 页面、宿主路由、
  动作处理器绑定及注销；`context.dart` 将对绑定/服务的注册挂到插件 effect scope。
- 不管：插件目录、清单解析、安装状态（`features/plugins`）；具体宿主页面/路由实现
  （`features/*/plugin.dart` 与 `app/composition/plugins/`）。

## 对外契约

- `PluginServiceToken<T>`：类型化能力 token；`PluginContext.provide` 压栈提供，
  卸载时恢复上一个 provider（或移除 token）。
- `PluginEventToken<T>` + `PluginEventBus`：类型化事件订阅随 scope 注销；内置
  `pluginActivatedEvent` / `pluginDeactivatedEvent` 生命周期事件。
- `HostPluginModule` / `CallbackHostPluginModule`：builtin 代码插件的激活入口；
  `HostPluginModule.dependsOn` 声明激活依赖。
- `PluginRuntime` 在激活失败时回滚已安装效果；重复激活先卸载旧 scope 再装载新 scope。
- `PluginBindings`：`registerTabPage` / `registerRoutes` / `registerActionHandler`
  均返回 disposer，后注册覆盖先注册并在注销时恢复。

## 不变量

- 插件卸载必须回收其全部效果；effect scope 按注册逆序释放，晚到的注册在已释放
  scope 上立即执行 disposer。
- 服务/绑定注册只能发生在插件自己的活跃 scope 内，脱离激活上下文注册抛 `StateError`。
- 内核不 import `lib/features/**`；生命周期事件在激活成功或卸载完成后才发出。
