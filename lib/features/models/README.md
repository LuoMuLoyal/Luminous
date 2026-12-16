---
id: luminous-feature-models
type: module-design
title: 模型设置 models
parent: luminous-architecture
status: active
owner: frontend
---
# lib/features/models — 助手模型设置

一句话：管理用户自配的模型提供商、连接与模型，并维护助手唯一生效的模型 / 推理强度选择。

## 职责与边界

- 管：内置提供商模板与自定义提供商的创建（仅 API Key 连接；OAuth / 云端账号授权展示为不可用）、模型发现与增删改、连通性测试、模型选择（部署默认或某个已配置模型 + reasoning effort）。
- 不管：助手对话与消息流（assistant）、私有附件上传（files）、联网与 MCP 连接器（settings/connectors）、本地模型（settings/ai/local-model）。

## 对外契约

- 路由（presentation/routes.dart）：`/settings/ai/models`、`/settings/ai/models/add`，由 `lib/app/router.dart` 注册；设置 → AI 页提供入口。
- 选择状态由 `modelsControllerProvider` 持有，唯一写入经由 `AssistantModelsRepository.putModelSelection`；对话输入栏的模型选择器位于 `lib/app/composition/models/`（composition 缝），不反向依赖 assistant 的展示层。
- 助手能力（`AssistantCapabilities.model` / `assistantControllerProvider.loadCapabilities`）是所选模型是否可用的运行时事实源；选择变更后立即刷新。

## 不变量

- 模型选择只存在服务端一份；客户端不另存本地副本，加载失败保留错误状态而不是假默认值。
- 切换模型时推理强度只在目标模型声明支持该档位时保留，否则回到默认（`resolveEffortAfterModelChange`）。
- OAuth / 云端授权流程不实现：模板或连接需要这些认证方式时明确提示不可用，不发起授权跳转。

## 依赖禁区

- presentation 不 import 其他 feature 的 data / presentation；assistant 集成只能通过 `lib/app/composition/models`。
- 不手写生成 DTO 字段；请求/响应映射集中在 `data/repositories/lucent.dart`。
