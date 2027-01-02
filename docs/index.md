---
okf_version: "0.3"
title: Luminous
description: Flutter 客户端的产品事实、架构决策与操作手册，供人和 agent 直接读取。
---

# 产品事实（product/）

- [产品定位与目标](product/product-vision.md) — 定位、主张、目标用户、核心交付面、平台策略
- [产品差异与创新点](product/product-differentiation.md) — 结构性缺陷、创新点、检索方案横向对比、设计取舍
- [0.1.0 范围与 AI 能力边界](product/product-mvp-scope.md) — 范围、不包含项、AI 能力边界、成功标准
- [表面信息架构](product/product-information-architecture.md) — 表面清单、默认装配、禁放语义、Today 首屏裁决
- [用药安全与隐私边界](product/product-safety-privacy.md) — 用药安全、知识来源边界、隐私控制点、分享与埋点口径

# 为什么这样设计（explanation/）

- [覆盖率与弃权](explanation/coverage-and-abstention.md) — 缺失如何表示、覆盖率如何传递、何时弃权
- [检索与知识底座](explanation/retrieval-and-knowledge-bases.md) — 双图谱、检索范式、确定性入图、命题级溯源
- [可编排表面](explanation/composable-surfaces.md) — 组件注册、布局持久化、乐观并发、生成式准入
- [插件架构与边界](explanation/plugin-architecture.md) — 可撤销插件内核、清单贡献、profile/bundle 与可执行插件边界

- [项目治理](explanation/project-governance.md) — 治理机制与阶段总纲
- [AI 开发工作流](explanation/ai-development-workflow.md) — MCP、app-side AI seam、flag、CI env
- [动画分级体系](explanation/motion-hierarchy.md) — 动效分层与降级

# 是什么（reference/）

- [Luminous 架构](reference/architecture.md) — 目录与分层
- [状态管理 Riverpod](reference/state-management.md) — Riverpod 约定与 DataChangeBus
- [数据层](reference/data-layer.md) — 网络栈、错误映射与本地持久化
- [路由 GoRouter](reference/routing.md) — 路由约定
- [设计系统](reference/design-system.md) — token 体系与组件规范
- [Forui](reference/forui-reference.md) — Forui 本地约定
- [本地化](reference/localization.md) — l10n 工作流与分片划分
- [OpenAPI 客户端与契约生成](reference/openapi-client.md) — API 客户端合同规则
- [术语表](reference/Glossary.md) — 术语单一来源
- [ADR](reference/adr/README.md) — 架构决策记录

# 怎么做（howto/）

- [新建 feature](howto/add-new-feature.md) — 目录与分层约定
- [新增文案](howto/add-localization.md) — 新增用户可见文案的 ARB 分片流程
- [再生成 API 客户端](howto/regenerate-api-client.md) — 契约变更后的再生步骤
- [出发布包](howto/build-release-artifacts.md) — 各平台构建与排错

# 台账

- [TODO](TODO.md) — 延后项与缺口跟踪
- [迁移日志入口](logs/MigrationLog.md) — 逐日条目在 `logs/migration-log/`
