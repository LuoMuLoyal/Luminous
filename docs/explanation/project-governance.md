---
type: architecture-design
title: 项目治理
description: 治理机制与阶段总纲。
status: stable
generated:
  by: "team:frontend"
  at: "2026-10-03T00:00:00Z"
x-luminous-id: luminous-governance
x-luminous-parent: /reference/architecture.md
---

# Project Governance

## 维护模式

- 单人维护者负责设计、开发、测试和部署决策。
- 无团队分工、无 PR 审查要求、无多方审批流程。

## 架构

- 模块化单体（NestJS modules）优先于微服务。
- 每个 Lucent `@Module` 边界清晰，未来可抽取，但当前无拆分计划。

## 测试工具链

- Lucent 使用 Vitest。
- Luminous 使用 Flutter 内置 test + integration_test 集成测试。

## 仓库布局

- 工作区根（非 git）下并列两个主仓库：`Lucent`（NestJS 后端 + Web monorepo，成员含
  `apps/monolith`、`apps/site`、`apps/lumine` 等）与 `Luminous`（Flutter 客户端）；另有独立的
  `Luminous-watch`（Wear OS 伴侣）与只读的数据/运维目录。
- 两个仓库各自有 `package.json` / `pubspec.yaml`、`node_modules` 和 git 历史；跨仓库契约由 Lucent 的
  OpenAPI spec 持有。
- 曾经的 `Luminous-site` 已并入 Lucent 的 `apps/site`；`Luminary` 与 `Luminous/backend` 均已不存在。
- `DrugDataBase/` — 本地药品数据集，非源码。

## 产品表面

- 移动端、桌面端与手表端均为已实现表面；**桌面端与手机端地位平等**，共用同一套 Flutter + KMP 客户端、设计语言与业务语义，差异体现在布局与密度（见 [ADR-0008](../reference/adr/0008-desktop-independent-web-product-route.md)）；手表端是独立的 Wear OS 应用（`../Luminous-watch`）。
- 底部 tab 为 `today / record / medicine / review / mine` 五个运行时入口；`report` 的用户任务和名称已改为「回顾」（review，`lib/features/review/`、`Routes.review`），`/report` 保留为兼容路由。
- 现有 Flutter Web 应用保持当前维护边界。
- 网站（Lucent `apps/site`）当前是竞赛/营销首页，不做签入式报告预览。
- 桌面端与手机端共用同一个 Flutter + KMP 客户端与 Lucent 后端；桌面专属的布局与交互在 `lib/features/shell/` 承载。任一端的改动需同时覆盖另一端，两端互不阻塞发布。

## 工作阶段总纲

本节决定每个时期先做什么、暂时不做什么；短期任务放 `plans/`，完成后删除。

### 使用规则

- 同一时间只激活一个主要阶段。
- 阶段切换依赖可观察结果，不依赖主观感觉。
- 出现 P0 问题时暂停当前阶段先处理。
- 完成阶段任务后追加迁移日志，稳定约束沉淀到测试与对应 feature 的 README。

### 优先级定义

- **P0**：用户可见破损、overflow、崩溃、核心流程不可用、测试门失败。
- **P1**：影响演示可信度的问题——假数据、登录态/空态混乱、硬编码日期、文案未本地化。
- **P2**：长期维护债——Provider 重整、路由拆分、Clock 注入、组件抽象整理、UI 一致性。
- **P3**：扩展探索——新能力、新输入形态、地图/外部服务、非核心垂直场景。

### 当前阶段：0.1.0 发布验证

- 目标：完成现有版本的真实联调、发布验证和 `0.1.0` 正式发布；优先修复阻断联调、验证或发布的问题。
- 联调期间不启动健康事件 schema、主动建议重构、数据口径迁移或 Review 重做。
- 门禁命令：

```powershell
flutter analyze
flutter test
dart run scripts/workflows/daily.dart
```

- 需要真实端到端信心时运行 `dart run scripts/workflows/fullstack.dart`。
- 发布前检查：
  - 文档与发布材料不把产品闭环方向写成已实现能力。
  - 活跃 `plans/` 中没有已完成但未删除的计划。
  - 不把 P2/P3 能力写成当前 P0/P1 承诺。

### 后续阶段：P2/P3 扩展探索

- 进入条件：P0+P1 移动端闭环稳定，且每个场景有产品决策、后端合同和验证方式。

## 文档治理

- `docs/` 按 **OKF v0.3** 组织：一概念一文件、YAML front-matter、概念间相对链接成图，
  `docs/index.md` 是带 `okf_version` 的 bundle 根。front-matter 只使用规范定义的键
  （`type` / `title` / `description` / `status` / `generated` / `stale_after` / `tags`）；
  生产者私有信息走 `x-luminous-*` 扩展键（`x-luminous-owner` / `x-luminous-id` /
  `x-luminous-parent`）。消费方不得拒绝未知键，因此扩展键不损害互操作。
- `scripts/docs/verify.dart`（默认模式）：文档新鲜度通报（`stale_after` 已过，或未声明时
  `generated.at` >90 天；`status: deprecated` 未归档），不阻断；旧 doc-map.yaml 变更覆盖映射
  （含 pre-commit 的"改代码未动 docs"门禁与报告步骤）已于 2026-09-15 观察期满整体退役。
- `dart run scripts/docs/verify.dart --verify`：校验文档链接完整、OKF front-matter 完整
  （`type` / `status` / `generated.by` / `generated.at`）、新鲜度、当前概念的阅读入口
  （被其他文档链接）、`lib/features/*` README 覆盖完整性；已接入每日检查（阻断式）。
- `scripts/docs/links.dart --changed`：pre-commit 只检查变更文档的外链；变更集含文档删除/重命名时全量扫描以捕获指向已删文档的入链。
- 七条自定义 lint 规则（`tool/luminous_lints`）的规则清单与豁免路径以 `AGENTS.md` 的 "Custom Lint Rules" 一节为准；`links.dart` 的 `exemptRepoPaths` 豁免面保持最小——当前仅剩 archive 归档文档的 `auth_form_mixin` 旧路径一条，待归档文档下次触碰时随路径与退役 wikilink 一并修正后删除（见 `docs/TODO.md`）。
- 迁移日志条目描述变更范围与验证结论，不写需要持续同步的精确数字（如测试总数）。
- `scripts/contract/verify_openapi.dart` 校验 Lucent OpenAPI JSON 与生成客户端 `generated/lucent_api/` 布局（入口文件与 Today Analysis API 关键端点存在）。
- ARB 文件按功能模块拆分为 `lib/l10n/src/{fragment}_{locale}.arb`，通过 `scripts/l10n/arb_tools.dart` 合并。**绝对不要直接编辑 `app_zh.arb` / `app_en.arb`**。
- `lib/l10n/AGENTS.md` 是 l10n 目录的专用规则文件。

## CI/CD

- 三个发布工作流都先校验 `LUCENT_BASE_URL` 非空再构建：必填缺失直接失败，避免发出访问不到后端的包；可选变量（`SENTRY_DSN`、`SUPPORT_EMAIL`、`JPUSH_APP_KEY`、`WECHAT_*`）缺失只 warning 并关闭对应能力。
- `deploy-web.yml` 的 Flutter Web 发布构建为纯 dart2js + canvaskit（不用 `--wasm`：wasm 默认渲染器 skwasm 在移动浏览器有布局 bug），服务移动 web 主战场（安卓 Chrome / 鸿蒙过渡）；桌面/大屏 Web 冻结，不扩展构建形态。
- workflow 按关注点拆分：`ci.yml` 只做门禁，发布按平台拆成 `deploy-android.yml` / `deploy-ios.yml` / `deploy-web.yml`，见 `.github/workflows/README.md`。校验与产物分属不同文件，产物失败不牵连 PR 门禁，权限也各自最小化。
- `deploy-ios.yml` 跑在 GitHub 托管 `macos-latest` 上，用 `flutter build ios --release --no-codesign` 产出未签名 IPA：开发机是 Windows，本地无法编译 iOS，CI 同时是唯一的编译验证面。签名分发与 TestFlight 需要 Apple 证书与描述文件，未接入（见 `docs/TODO.md`）。
- 发布工作流把 secret 先落到 job/step 的 `env:`，再以 `--dart-define=KEY="${KEY}"` 引用，不把 secret 直接插进命令行。
- 四个 workflow 都必须先 `Bootstrap generated sources` 再 `Build generated API client`：`generated/lucent_api` 是独立 package，根 `build_runner` 不会替它生成被 gitignore 的 `*.g.dart`，缺这步 `flutter build` / `flutter analyze` 在编译期直接失败。
- 环境变量明细见 [AI_Development_Workflow](ai-development-workflow.md)。
