# Luminous Docs

`docs/` 是一个 **Open Knowledge Format v0.3 bundle**：每个概念一篇 Markdown，开头是 YAML
front-matter，概念之间用相对链接连成图。`index.md` 是 bundle 根（带 `okf_version`），
面向 agent 的渐进式披露入口；本文件是给人用的导航。阅读规则与文档规则以仓库根
`AGENTS.md` 为准。

## 产品事实（product/）

每篇只负责一件事。

- [Product Vision](product/product-vision.md) — 定位、主张、目标用户、核心交付面、平台策略
- [Product Differentiation](product/product-differentiation.md) — 五个结构性缺陷、十项创新点、检索方案横向对比、设计取舍
- [Product Mvp Scope](product/product-mvp-scope.md) — 0.1.0 范围、不包含项、AI 能力边界、成功标准
- [Product Information Architecture](product/product-information-architecture.md) — 表面清单、默认装配、禁放语义、跨表面规则、Today 首屏裁决
- [Product Safety Privacy](product/product-safety-privacy.md) — 用药安全、知识来源边界、隐私控制点、分享与埋点口径

## 为什么这样设计（explanation/）

- [Coverage and Abstention](explanation/coverage-and-abstention.md) — 缺失如何表示、覆盖率如何传递、何时弃权
- [Retrieval and Knowledge Bases](explanation/retrieval-and-knowledge-bases.md) — 双图谱、检索范式、确定性入图、命题级溯源
- [Composable Surfaces](explanation/composable-surfaces.md) — 组件注册、布局持久化、乐观并发、生成式准入
- [Project Governance](explanation/project-governance.md) — 治理机制与阶段总纲
- [AI Development Workflow](explanation/ai-development-workflow.md) — MCP、app-side AI seam、flag、CI env
- [Motion Hierarchy](explanation/motion-hierarchy.md) — 动效分层与降级

## 是什么（reference/）

- [Architecture](reference/architecture.md) — 目录与分层
- [State Management](reference/state-management.md) — Riverpod 约定与 DataChangeBus
- [Data Layer](reference/data-layer.md) — 网络栈、错误映射与本地持久化
- [Routing](reference/routing.md) — 路由约定
- [Design System](reference/design-system.md) — token 体系与组件规范
- [Forui Reference](reference/forui-reference.md) — Forui 本地约定
- [Localization](reference/localization.md) — l10n 工作流与分片划分
- [OpenAPI Client](reference/openapi-client.md) — API 客户端合同规则
- [Glossary](reference/Glossary.md) — 术语表
- [ADR](reference/adr/README.md) — 架构决策记录,可改写、被取代则冻结
- generated/ — 机器生成清单(design tokens / routes / features),禁手编,变更由 CI diff 校验

## 怎么做（howto/）

- [Add New Feature](howto/add-new-feature.md) — 新建 feature
- [Add Localization](howto/add-localization.md) — 新增文案
- [Regenerate Api Client](howto/regenerate-api-client.md) — 再生成 API 客户端
- [Build Release Artifacts](howto/build-release-artifacts.md) — 出发布包(Android/iOS/Web/Windows/Linux/HarmonyOS)与构建排错

## 台账（根 / logs/）

- [TODO](TODO.md) — 延后项与缺口跟踪;硬生命周期:完成即删行
- [MigrationLog](logs/MigrationLog.md) — 变更日志入口,逐日条目在 `logs/migration-log/`
- [Removed_From_Active_Scope](archive/Removed_From_Active_Scope.md) — 归档范围说明

`doc-map.yaml` 变更覆盖映射已于 2026-09-15 观察期满退役；文档治理检查由
`scripts/docs/verify.dart --verify`（链接/元数据/新鲜度/阅读入口/feature README 覆盖）
与 `scripts/docs/links.dart`（正文路径）承接。

## 放置规则

- explanation/ 回答「为什么这样设计」;product/ 回答「产品域事实」;reference/ 回答
  「应该是什么样」;howto/ 回答「怎么做」;logs/ 只追加;archive/ 只进不出。
- **一份文档只负责一件事**：新增内容先问它属于哪一件，再决定是并入已有文档还是新建。
  跨文档只放链接，不复述另一篇的结论。
- 不新增手写「现状叙事」文档(`Active_*` / `*_Snapshot` 式);断言进测试,约束进
  feature README,决策进 adr/,过程进 plans/。
- 新增文档必须放对目录并带 OKF front-matter（`type` / `status` / `generated` /
  `description`，owner 与图关系用 `x-luminous-*` 扩展键）；读完没有行动价值的文档不值得
  存在。