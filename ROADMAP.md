# Luminous Roadmap

This document describes the planned evolution of the Luminous client. It is a living document, and
directions shift as the product and community grow.

Task-level deferred work lives in [`docs/TODO.md`](docs/TODO.md); this file carries the direction
that ledger serves.

## Status

Luminous is at `0.1.0-dev`. Six delivery surfaces exist — Android, HarmonyOS, Web, Windows, Linux
and the Wear OS watch companion — and the app is deployed and reachable from outside. No stable
release has shipped, and the product direction is a long-term health agent: low-burden sparse
records, inspectable personal context, coverage-aware daily / weekly / monthly insights, proactive
suggestions, and contextual AI answers. Food, water, sleep, mood, symptoms, activity and medicine
are peer domains.

**What works today**

- Five composable surfaces: Today / Record / Medicine / Review / Mine, plus a full-screen Assistant.
  Every surface is assembled from registered components; users choose which appear, in what order
  and at what width tier.
- Six delivery surfaces: Android, iOS, HarmonyOS (`ohos/` Web shell), Web, Windows, Linux, plus the
  independent Wear OS companion app under `../Luminous-watch`.
- Authentication: email password / code login, Logto OAuth and Pocket ID passkey through the system
  browser with automatic callback return, account deletion via verification code, device-session
  management with remote revocation, login throttling and password re-authentication for sensitive
  operations. Cloudflare Turnstile gates registration and, on demand, sign-in.
- Daily records: water, meal, vital, mood, symptom, activity, note and sleep, with quick entry
  (single tap records, long press opens settings), undo, calendar navigation, timeline filtering,
  meal photo analysis, and natural-language candidate records confirmed by the user.
- Medicine: medicine box, dose schedules and dose logs (taken / skipped, only on real schedule
  slots), risk check, barcode scanning, box photo recognition (on-device OCR and cloud paths),
  dual-source search, and a pharmacological relation network with list and graph variants.
- Proactive suggestions: server-side rule engine materialised at write time, one primary card plus
  at most two secondary cards, with four feedback actions (done / later / not applicable / never
  show again) that genuinely participate in filtering.
- Assistant: streaming chat with multi-intent routing, source-split retrieval, source expansion with
  coverage and uncertainty, proposal-based writes requiring explicit confirmation, conversation
  list, regenerate, and a capability panel.
- Health observation: user-confirmed start and end, per-day check-ins (better / same / worse),
  related causes and medicines, and a four-part review on completion.
- Review: week / month switch, coverage overview that jumps to the matching trend card, single
  dimension trends with coverage footnotes, an explicit abstain state when evidence is thin, a cold
  start recording guide, and visit-summary preview / PDF export / revocable share.
- Visit summary privacy: field-level selection (free-text notes off by default), one filter view
  shared by preview, PDF and share link, shares storing only a token hash, owner-visible access
  counts, and revocation.
- Settings: theme, language, accessibility (four font steps, high contrast, reduce motion),
  notification preferences and do-not-disturb, AI context switches per data source, data export,
  offline retention and image quality, storage management, help and about, and seven compliance
  document categories readable while signed out.
- Offline: Drift local database with cache-first repositories, `SyncWorker` replay with backoff, a
  pending-sync queue, and data-retention cleanup. Native platforms encrypt the local database
  (SQLCipher); Web keeps tokens in memory and an httpOnly cookie.
- Observability: W3C trace context injected per request, `traceId` persisted on failed offline
  entries, and Sentry reporting on the same identifier. Log sinks fall back to a local Talker.

Capability-level state, constraints and invariants live with the code: each feature's `README.md`
states what that feature owns and what it guarantees, and the tests carry the behavioural
assertions.

**What's missing**

- Stable release: still in development.
- App-store distribution: signing certificates, provisioning profiles and TestFlight are not wired
  up. The iOS lane produces an unsigned IPA that must be re-signed locally.
- The full-stack emulator lane is local-only; hosted CI does not run it.

## Directions

Current priorities follow [Product Vision](docs/product/product-vision.md) and
[MVP Scope](docs/product/product-mvp-scope.md).
[ADR-0007](docs/reference/adr/0007-event-led-sparse-record-product-loop.md) is retained as the
superseded historical decision for the already implemented event-loop program.

### Current release → `0.1.0`

Finish integration, verification and release of the existing runtime.

- Fix only the defects that block current integration or release.
- Run the full mobile and full-stack release gates.
- Keep the Review and Today surfaces consistent with their feature documentation.

### User-value validation

Validate six questions with real users before changing the five surfaces or committing to further
platform work: low-burden input choice, minimum useful fields, helpful versus annoying proactive
advice, contextual AI versus a generic model, value during non-sick weeks, and trust in
cross-day/month data access. The research material prepared so far, including its adversarial review
of surface-restructuring proposals, is in
[`research/01-用户价值调研/record-review-assistant-纵向洞察归属与Tab验证.md`](research/01-用户价值调研/record-review-assistant-纵向洞察归属与Tab验证.md).
That document is input and a hypothesis list, not a decision.

### P2 → Long-term companion core

Build only the capabilities required to test the companion hypothesis on the stable foundation.

- **Low-burden inputs**: compare photo, natural language, one-tap and verified passive sources per
  domain; do not require one universal input method.
- **Coverage-aware insight contract**: daily / weekly / monthly facts, source coverage, limited
  patterns and an explicit abstain state; no composite score or generic AI report.
- **Proactive companion triggering**: allow ordinary lifestyle records to trigger bounded analysis
  when evidence and action value are sufficient.
- **Health context and memory controls**: separate chat memory from health memory; make cited records
  inspectable, correctable, revocable and deletable.
- **Contextual AI evaluation**: blind-test structured personal context against no context and
  user-written background before claiming differentiation.

### P3 → Adaptive companion

- **Suggestion adaptation**: calibrate timing, frequency, suppression and feedback through
  controlled experiments; do not optimise only for clicks.
- **Red-flag rules**: fixed, reviewed rules for high-risk symptom patterns with static safety copy
  and professional-help boundaries.
- **Smart reminder priority**: context-aware reminder scheduling based on recording patterns and
  confirmation latency (requires Lucent rule extension).
- **Verified health bridge**: optional read-only integration only for verified devices, regions,
  services and developer access; never a core data prerequisite.
- **Quick-entry widget**: Android home screen and iOS Lock Screen widgets for one-tap water logging
  and medication status.
- **Embedded assistant**: inline AI entry points in Today / Medicine / Review instead of
  standalone-only access.

### Scale & platform → `2.0.0`

- **Family profiles**: multi-user household management, dependent care.
- **Additional wearable surfaces** beyond the current Wear OS companion.
- **Internationalization**: additional locales, timezone-aware scheduling, region-specific health
  guidelines.

## Versioning

| Version     | Theme                                       | Status      |
| ----------- | ------------------------------------------- | ----------- |
| `0.1.0-dev` | Current integration and release preparation | In progress |
| `0.1.0`     | Existing runtime release                    | Planned     |
| `0.2.0+`    | Long-term companion core experiments        | Candidate   |
| `1.0.0`     | Stable, user-validated companion loop       | Candidate   |
| `1.1.0`     | Evidence-led refinement                     | Candidate   |
| `1.2.0`     | Adaptive companion / platform expansion     | Candidate   |
| `2.0.0`     | Scale & platform                            | Planned     |

Releases follow [Semantic Versioning](https://semver.org/). Each release passes the full
`flutter analyze` + `flutter test` + `dart run scripts/workflows/daily.dart` gate before publish.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md) for development setup, code
conventions, and documentation rules.

## Feedback

This roadmap is open to discussion. Open an issue with the `roadmap` label to propose changes,
suggest priorities, or flag missing items.