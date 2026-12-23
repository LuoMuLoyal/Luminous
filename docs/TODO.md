---
type: reference
description: 延后项与缺口跟踪；完成即删行。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-23T00:00:00Z"
x-luminous-owner: frontend
---

# Luminous TODO

Last updated: 2026-12-23

本文件记录仍缺失或被故意门控的工作。当前实现状态以代码与 `flutter test` 为准；规划以 `plans/` 为准。

## 产品闭环（仅剩延后项）

Product Loop Program 的延后项如下。

### 平台与验证

- 纯数字药品查询的精确匹配
  - 当前前后端均不追加不可靠的数字特判；待有可验证的条码/批准文号语义后再立项

## 2026-09-02 代码审查遗留（08-30 / 09-01 review）

- 剩余 `!` 强制解引用：均为安全模式（有前置 null check），留待逐步清理

## Not in P0-P3 Scope

- Women-health / period management
- Sports recovery
- Specialist health packs
- Other smart devices (watch already shipped; speakers/hardware not planned)
- Family profiles
- Skin recognition
- Desktop-first workflows

## P2/P3 Gated But Not Blocking Right Now

- 当前边界之外的额外已审核药品规则扩展
- 跨来源药品归一化与未审核相互作用扩展
- 固定 red-flag 规则、审核过的 offline-care 升级文案、help-resource 完整性
- Agent-assisted support discovery 或 map-backed nearby-care lookup
- 当前边界之外更深的药品安全规则覆盖与更清晰的 unsupported / low-confidence wording
- Environment-driven Today 或 Mine 建议
- 真实药品条码/OCR/拍照/处方识别流程

## 2026-08-31 文档治理归并（Mock_Or_Deferred / Next_Plan 承接）

- 用药安全后续（原 Next_Plan）：Avoid-tier 升级策略（结构化 `avoid` 结论保持低于 red-flag）；DrugBank 同义词过度泛化（不同 NSAIDs 共享同义词）
- 通知通道边界：真实 FCM/APNs 厂商直推与真实 SMS 投递均不启动（JPush 条件回退已实现：本地通知优先，能力上报后仅本地不可达/未确认时后台 JPush；提醒投递历史 in_app/local/push 三通道已落库，SMS 通道仍无）
- 独立 More tab 或通用 utility hub：不启动
- 未明确批准的付费或需要资质的外部服务：不启动
- 导出生命周期刻意轻量：无页内请求历史列表、无显式重试队列、clinic share link 无应用内链接管理（只能重新生成）

## 2026-08-31 文档治理遗留（doc-governance-overhaul 收尾）

- 自定义 lint 规则 IDE 插件集成：主包 `source_gen` 约束钉 analyzer 13.x，而 analysis server 要求插件与内置 analyzer 一致（14.x）；主包升级兼容 analyzer 14 后在 `analysis_options.yaml` 的 `plugins:` 接入 `luminous_lints`（当前仅 CLI 观察）

## 2026-10-30 arch_guard 剩余循环依赖

`arch_guard`（`dart run scripts/arch/guard.dart`，本地运行，不接 pre-push/CI）已从 7 组循环依赖降到 2 组，剩余两组暂按已知债务冻结在 `arch_guard_baseline.json`（只拦新增/扩大，不拦存量）：

- 259 文件主环（hub 是 `lib/app/router.dart`）：根因是 `core/widgets/**`（`back_button`、`required_dialog`、`connectivity_banner`、`page_state`）反向 import `lib/app` 的 router 与 session adapter，叠加 `app/composition` 内部 token↔装配互指。拆解要反转这两类接缝，工作量大于已修部分总和；`Routes` 常量表已下沉到 `lib/core/router/app_routes.dart`，那一步已消除 `core → app/router` 的一部分边
- `lib/core/database/database.dart` ↔ `daos/**`（15 文件）：DAO 反向 import 拿 `AppDatabase` 类型。
  **注意：把类型下沉到 `dao_owner.dart` 一类文件的思路已验证不可行**，别重复尝试。硬约束是
  drift 把 `AppDatabase`、生成的 `_$AppDatabase` 基类、全部 `$XxxTable` 表类型和 DAO mixin
  绑在 `database.dart` 这**一个库**里（`database.g.dart` 是 `part of 'database.dart'`），而
  `*.g.dart` 不得手改。于是「DAO 要 `AppDatabase`」与「`database.dart` 要 `@DriftDatabase(daos:)`
  列全 DAO」互为充要条件，不参与生成物就切不断。已实测失败的方案：① `part` 引入
  `AppDatabase`（表类型不在作用域）；② DAO 泛型改抽象基类 `implements GeneratedDatabase`
  （class，需重实现全部成员）；③ `typedef` 别名文件（别名仍须 import `database.dart`，
  环原样）；④ 把 `@DriftDatabase` 搬去新库（生成基类绑定注解所在库，搬走后生成物失效）；
  ⑤ drift_dev 的 `databases:` 选项（仅 CLI 迁移工具用，无独立库输出能力）。真要解开只能
  放宽「不得改生成物」并调整 drift 生成布局。
- 新引入循环由 `scripts/arch/guard.dart` 直接拦截；修完一组后 `dart run arch_guard --update-baseline` 收窄冻结清单
