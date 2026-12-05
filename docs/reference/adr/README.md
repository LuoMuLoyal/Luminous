# Architecture Decision Records

This directory contains Architecture Decision Records (ADRs) for Luminous.

## What is an ADR?

An ADR captures a significant architectural decision, the context that led to it, the options
considered, and the consequences. ADRs provide historical traceability for why the system is built
the way it is.

## ADRs are edited, not archived

An ADR is a **living document about a decision**. The rules:

- **The decision still holds but the text no longer matches the code** → correct it in place and
  move `generated.at` to the current date. A stale explanation is a bug, not history.
- **A later ADR replaces this decision** → add `Status: superseded by NNNN` at the top and set the
  front-matter to `status: deprecated` plus `superseded_by: /reference/adr/NNNN-....md` (OKF §5.4).
  A superseded ADR stays at its path so links and history keep working; it is the one place where a
  deprecated concept does not move to `docs/archive/`.
- **A new decision** → new file, next number, `status: draft` until it is agreed.

Do not write "kept verbatim under the append-only rule" style notes: a decision is either corrected
or frozen.

## Naming

```
NNNN-lowercase-title-with-dashes.md
```

- `NNNN`: sequential number, zero-padded (0001, 0002, ...)
- Title: short, descriptive, kebab-case

## Status Values

- `proposed` — under discussion, not yet implemented
- `accepted` — approved and implemented (or planned for implementation)
- `deprecated` — replaced by a newer ADR; reference the superseding ADR
- `superseded` — no longer applicable

## Template

```markdown
# ADR-NNNN: Title

- **Status**: proposed | accepted | deprecated | superseded
- **Date**: YYYY-MM-DD
- **Deciders**: [list]

## Context

What is the issue or decision point? What constraints or forces are at play?

## Decision

What did we decide to do?

## Options Considered

| Option   | Pros | Cons |
| -------- | ---- | ---- |
| Option A | ...  | ...  |
| Option B | ...  | ...  |

## Consequences

What becomes easier or harder as a result of this decision?
```

## Index

- [0001](0001-riverpod-state-management.md)
  - Title: Riverpod State Management
  - Status: accepted
  - Date: 2026-05-30
- [0002](0002-gorouter-navigation.md)
  - Title: GoRouter Navigation
  - Status: accepted
  - Date: 2026-05-30
- [0003](0003-riverpod-generator-and-auth-guard.md)
  - Title: riverpod_generator 与 Auth-Guarded Provider 工厂
  - Status: accepted
  - Date: 2026-07-10
- [0004](0004-network-layer-separation.md)
  - Title: 网络层职责分离 — LucentDioClient 拆分与 API 访问简化
  - Status: accepted
  - Date: 2026-07-10
- [0005](0005-result-type-and-error-handling.md)
  - Title: Result 类型与统一错误处理（fpdart + LucentFailure；旧自建 Result 方案已取代）
  - Status: accepted (amended 2026-08-18)
  - Date: 2026-07-10
- [0006](0006-local-persistence-drift.md)
  - Title: 本地持久化与离线策略 — Drift
  - Status: accepted
  - Date: 2026-07-10
- [0007](0007-event-led-sparse-record-product-loop.md)
  - Title: 事件期优先且允许稀疏记录的产品闭环
  - Status: superseded（2026-08-15 被长期健康伙伴方向取代）
  - Date: 2026-08-07
- [0008](0008-desktop-independent-web-product-route.md)
  - Title: 桌面端采用独立 Web 产品路线
  - Status: accepted (amended 2026-09-27: 客户端代码归属改为独立前端仓库; amended 2026-12-01: 该仓库已并入 Lucent; amended 2026-11-01/02: Flutter 桌面端恢复为一等平台)
  - Date: 2026-08-16
- [0009](0009-local-database-encryption.md)
  - Title: 本地数据库静态加密 — 引入时机与目标路线
  - Status: proposed
  - Date: 2026-09-08
