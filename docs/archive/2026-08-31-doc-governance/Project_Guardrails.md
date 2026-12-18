---
status: active
owner: frontend
quadrant: reference
updated: 2026-08-02
---

# Lumos Project Guardrails

Last updated: 2026-06-11

This replaces the long historical error audit as the current quick-read checklist.

## Documentation

- Do not duplicate the same fact across docs. Product decisions go in `Product_Vision.md`; current
   facts in `Current_State.md`; next work in `Next_Plan.md`; history in `MigrationLog.md`.
- Keep `docs/doc-map.yaml` aligned with real ownership boundaries. If a code path changes and its
   owning docs also change, update the mapping instead of teaching contributors tribal knowledge.
- Run `dart run scripts/check_doc_coverage.dart` when you are unsure which docs should move with a code
   change. It is warning-only, not a merge gate.
- Do not record implementation status, completed work, or current runtime truth in `Next_Plan.md`.
   If it is already true now, move it to `Current_State.md` or `MigrationLog.md`.
- **When a goal in `Next_Plan.md` is completed, delete it from `Next_Plan.md`; do not mark it
   complete there.** Move the resulting current-state facts to `Current_State.md` and record the
   change in the daily `migration-log/YYYY-MM-DD.md`.
- Active multi-step execution plans belong in `../plans/`, not in `docs/` and not in the workspace
   root.
- Do not keep old execution plans in active docs after they are superseded. Move useful decisions
   into the owning doc and delete the plan.
- Do not use migration logs as current source of truth; they are historical records only.
- `Lumos-docs/` is a slow-updating showcase site, not a reference. Treat `Lucent/docs/` and
   `Luminous/docs/` inside each repo as the authoritative source.

## Contracts

- Do not hand-maintain API prose. Lucent controller/DTO code plus `Lucent/docs/reference/generated/openapi.json` is the
   contract.
- After exporting Lucent OpenAPI, run `dart run scripts/bootstrap_generated_sources.dart`; the
   repository-owned filtered generator keeps the generated package on the project SDK constraint.
   `dart run scripts/verify_lucent_openapi_sync.dart` also checks the Today Analysis GET/refresh
   methods exist in the generated client.
- After Lucent API changes, run `pnpm export:openapi`, then regenerate Luminous with
  `dart run scripts/bootstrap_generated_sources.dart`.
- Do not run ad-hoc OpenAPI generator commands for normal work.
- Do not pass generated write DTOs into Flutter domain/presentation code when nullable clearing
   matters; use local write inputs or raw maps.
- For PATCH semantics, test omitted field, explicit `null`, and concrete value separately.

## Backend

- Do not use legacy Nest cache `store`; this repo expects `stores` / Keyv-backed Redis wiring.
- Do not assume cache TTL units; this repo treats cache-manager/Nest cache TTL as milliseconds.
- Do not convert DrugBank `full database.xml` to xlsx for routine import. Keep the scripted XML
   path.
- Do not write mutations that trust request DTO echo as final state; return persisted normalized
   data.
- Do not mutate sessions, identities, records, dose logs, or health context without scoping by
   current user.
- Do not add cloud credentials, SMTP passwords, OAuth secrets, or COS keys to source files.

## Frontend

- Do not let a feature's `data/` layer import another feature's `data/` layer. Cross-feature data
   access goes through **domain interfaces** (`domain/repositories/`).
- Do not let a feature's `presentation/` layer import another feature's `presentation/` providers.
   Use domain entities, the shared snapshot hub (`healthContextSnapshotProvider`), or the
   DataChangeBus instead.
- The `application/` layer may import other features' `domain/` layer (interfaces + entities) for
   cross-feature orchestration — this is the only cross-feature import allowed beyond `core/`.
- Do not add code to legacy folders: `lib/pages`, `lib/stores`, `lib/viewmodels`, `lib/components`.
- Do not use `Navigator.push(MaterialPageRoute(...))`; use GoRouter.
- Do not show full-page loading for pages with stable local chrome; use localized skeletons for
   backend-backed sections.
- Do not add page-local routine `SnackBar`; use shared feedback utilities.
- Do not add visible text without ARB/l10n.
- **Never edit `lib/l10n/app_zh.arb` or `app_en.arb` directly.** Edit fragments in
  `lib/l10n/src/` instead, then run `dart scripts/arb_tools.dart merge` + `flutter gen-l10n`.
  Direct edits to `app_*.arb` will be lost on the next merge.
- Do not let signed-out pages repeatedly call protected APIs; show stable signed-out state or route
   to login.
- Do not present mock/static/unsupported features as real capability.
- Do not leave user-visible copy that literally says `mock data` once a real or deferred boundary
   has been defined; use neutral placeholder wording instead.
- Do not let deferred capability drift into ambiguous half-active UI. If a future feature must stay
   visible before its contract exists, keep it clearly placeholder-only and keep docs in sync with
   that choice.
- For mobile UI refinement, "avoid nested boxes" means keep the necessary outer section panel and
   replace only inner cards with rows, dividers, pills, or controls. Do not flatten an entire
   section into loose dividers when the outer panel provides visual grouping.
- The mobile bottom navigation is frozen as `today / record / medicine / report / mine`. Do not
   add or revive a generic More tab; route low-frequency utilities through Mine, contextual Today
   actions, or defer them.
- Do not hide shared business data under one page feature just because it was first used there. If
   the same provider/service is consumed by Mine, Medicine, and Settings, move it to a neutral
   feature boundary such as `features/support/` instead of leaving it nested under `settings`.
- Keep design-system primitives in `lib/core/design/`. Do not split responsive breakpoints or theme
   seed colors into parallel `core/constants` files when they are part of the same UI token system.
- Prefer `ResponsiveSizing` helpers or `Spacing` over literal widths/heights for
   layout-affecting dimensions. Fixed values are acceptable only for hairline dividers, minimum tap
   targets, or one-off decorative details.
- New dialogs must use `showAppDialog` / `AppDialogShell`
   (`lib/core/widgets/common/app_dialog_shell.dart`) instead of hand-writing the `Dialog` +
   `ConstrainedBox` + `SafeArea` + `Padding` + scroll wrapper.
- Auth form validation must reuse `AuthValidationMixin` / `CooldownTimerMixin` from
   `lib/features/auth/presentation/providers/shared/form_mixin.dart`; do not duplicate email regex,
   code/password validation, or cooldown timer logic.
- Prefer `flutter_hooks` (`useTextEditingController`, `useEffect`, etc.) for widget-local lifecycle
   over manual `initState`/`dispose` in `StatefulWidget`. Convert new widgets to
   `HookConsumerWidget` / `HookWidget` when they need controllers, focus nodes, timers, or
   animation controllers.
- Use `email_validator` instead of hand-written email regex.
- Always check `mounted` / `context.mounted` before calling `Navigator.pop`, `setState`, or showing
   feedback after async work. Prefer `safePop()` wrappers or early-return guards.

## CI/CD And Generated Files

- Lucent deploy currently uses app image `latest`; there is no automatic image rollback.
- Do not edit generated Prisma client manually.
- Do not manually normalize generated OpenAPI client Markdown just to make diffs pretty.
- Generated OpenAPI client whitespace warnings are handled via `.gitattributes`; do not add
   repo-specific cleanup steps just to strip generated trailing spaces.
- Do not describe the Android emulator + Lucent test-runtime lane as already covered by GitHub
   Actions. The current CI boundary is repo-safe Flutter checks only; full-stack E2E remains a
   local/manual gate through `scripts/run_fullstack_checks.dart`.
- `luminous-cd.yml` validates required GitHub secrets (`LUCENT_BASE_URL`, `SENTRY_DSN`) before
   the Flutter Web build; missing secrets fail the pipeline early instead of injecting empty
   strings into `--dart-define`.

## Verification

- Backend focused change: `pnpm lint:check`, `pnpm build`, relevant tests, `pnpm export:openapi` if
   API changed.
- Frontend focused change: `flutter analyze`, relevant tests or `flutter test`.
- Cross-contract change: run both backend OpenAPI export and Luminous client regeneration.
- Prefer `dart run scripts/run_daily_checks.dart` for repo-safe frontend verification and `dart run
   scripts/run_fullstack_checks.dart` for the local emulator gate instead of retyping long command
   chains.
- Run emulator integration tests sequentially per device. Do not run multiple `flutter test
   integration_test/... -d emulator-5554` commands concurrently against the same emulator; they can
   race app install / VM service attachment and fail with device-level errors.
- Long-running emulator tests need an explicit timeout and investigation path. If a single scenario
   stalls for minutes, inspect the test wait condition and device logs instead of repeatedly
   waiting for the same timeout.
