---
type: architecture-design
title: Riverpod State Management
description: 决定以 Riverpod 作为唯一状态管理方案。
status: stable
generated:
  by: "team:frontend"
  at: "2026-12-04T00:00:00Z"
x-luminous-id: luminous-adr-0001
x-luminous-parent: /reference/architecture.md
---

# ADR-0001: Riverpod State Management

- **Status**: accepted
- **Date**: 2026-05-30
- **Deciders**: LuoMuLoyal

## Context

The Flutter app needed a state management solution that supports reactive UI, dependency injection,
and testability. The legacy codebase used GetX (`GetBuilder` + `Get.put`), which coupled business
logic tightly to the widget tree and made testing difficult.

## Decision

Migrate all state management to `flutter_riverpod`. Use `StateNotifier`/`AsyncNotifier` for mutable
state, `Provider` for DI, and `FutureProvider`/`StreamProvider` for async data.

## Options Considered

| Option | Pros | Cons |
|--------|------|------|
| Riverpod | Compile-safe, testable without widget tree, auto-dispose, family/modifier API | Learning curve for provider scoping |
| Bloc | Strong separation of events/states, popular in enterprise Flutter | Boilerplate-heavy, event classes add indirection for simple state |
| Provider | Simpler API, widely adopted | No compile-time safety, manual disposal, less powerful for complex state |
| GetX (keep) | Already in place | Tight coupling, hard to test, route/DI/snackbar mixing concerns |

## Consequences

- All state is testable without `WidgetTester` (unit-test providers directly).
- `ref.watch`/`ref.listen`/`ref.read` API is consistent across all provider types.
- Legacy `lib/stores/` and `lib/viewmodels/` are frozen; no new GetX code.
- Provider scoping (`ProviderScope`) allows per-test override of dependencies.
- `autoDispose` prevents memory leaks from stale providers.
- Cross-feature provider invalidation is handled by `DataChangeBus`
  (`lib/core/providers/instrumentation/data_change_bus.dart`) so features do not directly call
  `ref.invalidate()` on each other's providers.
