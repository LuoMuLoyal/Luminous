---
type: reference
description: 延后项与缺口跟踪；完成即删行。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-29T00:00:00Z"
x-luminous-owner: frontend
---

# Luminous TODO

Last updated: 2026-12-29

本文件记录仍缺失或被故意门控的工作。当前实现状态以代码与 `flutter test` 为准；规划以 `plans/` 为准。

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

- 通知通道边界：真实 FCM/APNs 厂商直推与真实 SMS 投递均不启动（JPush 条件回退已实现：本地通知优先，能力上报后仅本地不可达/未确认时后台 JPush；提醒投递历史 in_app/local/push 三通道已落库，SMS 通道仍无）
- 独立 More tab 或通用 utility hub：不启动
- 未明确批准的付费或需要资质的外部服务：不启动
- 导出生命周期刻意轻量：无页内请求历史列表、无显式重试队列、clinic share link 无应用内链接管理（只能重新生成）

## 2026-08-31 文档治理遗留（doc-governance-overhaul 收尾）

- 自定义 lint 规则 IDE 插件集成：主包 `source_gen` 约束钉 analyzer 13.x，而 analysis server 要求插件与内置 analyzer 一致（14.x）；主包升级兼容 analyzer 14 后在 `analysis_options.yaml` 的 `plugins:` 接入 `luminous_lints`（当前仅 CLI 观察）
