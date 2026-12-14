# Notice 101 — Requirements

Source of truth: `Assessment Brief.pdf` (primary), Master Development Instructions (secondary),
wireframe-based UI specification (tertiary). This document separates **official assessment
requirements** from **internal engineering targets**.

## 1. Project Objective & Scope

A small notice board on a single Flutter screen. Students see notices; unread items stand out;
tapping a notice expands it in place, marks it read immediately, and a failed save rolls back
kindly. English + Bangla, light + dark themes, mock API only.

### In scope
- Single Notices screen (list, filters, in-place expansion). No detail route.
- Mock API over local JSON asset with artificial delays and deterministic one-shot failures.
- Optimistic mark-as-read (individual + bulk) with rollback and Retry.
- Read-state persistence across restarts.
- Loading / Empty / Error / Caught-up states, pull-to-refresh, skeletons.
- Full EN/BN localization, light/dark themes.
- Feature-first Clean Architecture with Riverpod, go_router, dio, freezed, easy_localization.
- Automated tests, documentation, screenshots, screen recording, AI usage log.

### Out of scope / exclusions
- Real backend, real API keys, real student data.
- Random/flaky failures — only deterministic debug-controlled failures.
- Navigation drawer, bottom nav, search, auth, profile, settings, extra branding.
- Separate detail screen or route.
- iOS/macOS/Linux desktop builds as deliverables (code remains platform-capable).
- Database/ORM — SharedPreferences-level persistence only.

## 2. Official Functional Requirements (from brief + Master Prompt)

| ID | Requirement | Source |
|----|-------------|--------|
| FR01 | Notices fetched through a repository backed by a mock API serving local JSON (≈5s delay). Dio mock adapter or plain fake class acceptable. | Brief p.3; MP §7 |
| FR02 | All / Unread filter chips, reactive unread count badge. | Brief p.3 |
| FR03 | Pull-to-refresh. | Brief p.2 |
| FR04 | Tap expands notice in place showing full localized body; no separate detail screen. | Brief p.2–3 |
| FR05 | Optimistic mark-as-read on open; badge counts down immediately. | Brief p.2 |
| FR06 | Optimistic Mark all read with same rollback semantics. | Brief p.3 |
| FR07 | Individual and bulk rollback on save failure; unrelated successes preserved. | Brief p.2–3 |
| FR08 | Friendly localized snackbar with Retry on failure; no raw errors. | Brief p.2 |
| FR09 | Double-tap and concurrent-operation protection. | Brief p.3 |
| FR10 | Successful read state survives app restart (local storage). | Brief p.3 |
| FR11 | Skeleton loading visible for the full 5-second initial fetch. | Brief p.2 |
| FR12 | Empty state (mock response disabled). | Brief p.2 |
| FR13 | Error state with message + Retry; recovers after reconnect. | Brief p.2 |
| FR14 | Unread filter empty view: friendly "You're all caught up". | Brief p.2 |
| FR15 | Debug switch makes next load or save fail once (no random errors). | Brief p.3 |
| FR16 | Mock JSON: 12 notices, English + Bangla (category, time, read flag). | Brief p.3 |
| FR17 | English/Bangla via easy_localization; no hard-coded user text. | Brief p.3 |
| FR18 | Light and dark themes; colors/spacing from theme. | Brief p.3 |
| FR19 | Mandatory stack & architecture compliance (see §5). | Brief p.3; MP §3–6 |

## 3. Optional / Bonus Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| BF01 | Category filter chips (prioritized — visible in wireframe). | After core verified |
| BF02 | Swipe to mark read/unread with undo. | After core verified |
| BF03 | Attachment chip when a notice has a link. | After core verified |

## 4. Non-Functional Requirements (official)

- Latest stable Flutter, Dart 3. (Brief p.3)
- Stack: flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed,
  easy_localization, build_runner, compatible JSON serialization.
- Feature folders `features/<name>/{data,domain,presentation}`; screens never import data layer.
- `flutter analyze` clean, code formatted.
- Git repo with ≥3 meaningful commits; README with run instructions, key decisions,
  what was cut, future work, and full AI usage prompt log.
- Screenshots of every screen on one phone + 30-second screen recording.
- Unread obvious without relying on color alone.
- No raw errors/stack traces in UI; failed save "rolls back kindly".
- **Strict stateless UI (Phase 10.1 owner mandate):** all project-owned widgets
  are `StatelessWidget`/`ConsumerWidget`; no `StatefulWidget`, `State`/
  `ConsumerState`, `StatefulBuilder`, hook widgets, `setState`, widget-local
  mutable state, or widget-owned lifecycle/controller management. Riverpod is
  the sole state mechanism. Enforced by
  `test/architecture/stateless_ui_compliance_test.dart`. This supersedes all
  earlier lifecycle-based exceptions.

## 5. Mandatory Stack & Deliverables (official)

Stack: Flutter stable / Dart 3 · flutter_riverpod · riverpod_annotation + riverpod_generator ·
go_router · dio · freezed + freezed_annotation · easy_localization · build_runner ·
JSON serialization (json_serializable or freezed/json). Supporting (to verify):
shared_preferences, connectivity_plus, mocktail, flutter_test, integration_test.

Deliverables: git repo (≥3 commits) · clean analyze + formatted · README + docs set ·
AI_USAGE_LOG.md · screenshots of every state on one phone · 30s recording.

## 6. Measurable Acceptance Criteria (internal targets)

- AC-01: Cold start shows skeletons for ~5s, then populated list; pull-to-refresh repeats fetch.
- AC-02: Unread count badge equals count of `is_read=false` in current dataset; decrements
  instantly on open; restores on failed save.
- AC-03: Tapping unread notice expands card, shows full localized body, triggers exactly
  one POST; tapping again does not re-save.
- AC-04: Forced save failure → card returns to unread, badge restored, dark snackbar with
  Retry; Retry re-attempts the same operation once.
- AC-05: Mark all read → all cards read instantly; forced failure → full rollback + snackbar.
- AC-06: Read flags persist across real app restart (SharedPreferences hydrated into mock).
- AC-07: Offline → error state; reconnect + Retry → list loads. Forced load failure once →
  error state; second attempt succeeds.
- AC-08: Debug empty mode → empty state; Unread filter with zero unread and no
  temporarily visible expanded cards → caught-up state.
- AC-09: EN/BN toggle changes all UI strings and notice content; light/dark both legible.
- AC-10: `flutter analyze` zero issues; `dart format` clean; build_runner output reproducible.
- AC-11: Tests cover repository contracts, optimistic/rollback/concurrency logic, and all
  six UI states + caught-up.

## 7. Requirements Traceability Matrix

| Req | Source | Priority | Planned implementation | Verification | Status |
|-----|--------|----------|------------------------|--------------|--------|
| FR01 | Brief p.3 | Must | features/notices/data: Dio + mock adapter/interceptor, repository | Unit + widget tests | Done (Phases 07–13: data + device e2e via real provider chain) |
| FR02 | Brief p.3 | Must | Filter chips + derived unread count provider | Unit + widget | Done (Phase 10 widget + Phase 13 device e2e + swipe) |
| FR03 | Brief p.2 | Must | RefreshIndicator → notifier refresh | Widget + integration | Done (Phase 10 widget + Phase 16 physical pull-to-refresh verified via adb swipe) |
| FR04 | Brief p.2–3 | Must | Expanded-id state, animated card expansion | Widget tests | Done (Phase 10 widget + Phase 13 device e2e + swipe) |
| FR05 | Brief p.2 | Must | Optimistic notifier update before save | Unit tests | Done (Phase 09 unit + Phase 13 device read/bulk/rollback) |
| FR06 | Brief p.3 | Must | Bulk optimistic update | Unit tests | Done (Phase 09 unit + Phase 13 device read/bulk/rollback) |
| FR07 | Brief p.2–3 | Must | Snapshot/rollback per affected IDs | Unit tests | Done (Phase 09 unit + Phase 13 device read/bulk/rollback) |
| FR08 | Brief p.2 | Must | AppSnackbar + retry callback, localized | Widget tests | Done (Phase 10 widget + Phase 13 device e2e + swipe) |
| FR09 | Brief p.3 | Must | Pending-op set, guards in notifier | Unit tests | Done (Phase 09 unit + Phase 13 device read/bulk/rollback) |
| FR10 | Brief p.3 | Must | SharedPreferences read-flags store, hydration | Unit + integration | Done (Phase 08 + Phase 13 in-process + Phase 16 cold-process force-stop/relaunch verified on TECNO KF8) |
| FR11 | Brief p.2 | Must | Skeleton list during initial load (~5s) | Widget + integration | Done (Phase 10 widget + Phase 13 device ~8s initial load incl. 5s mock) |
| FR12 | Brief p.2 | Must | AppEmptyState | Widget tests | Done (Phase 10 widget + Phase 13 device e2e + swipe) |
| FR13 | Brief p.2 | Must | AppErrorState + connectivity-aware failure | Widget + integration | Done (Phase 10 widget + Phase 16 device radio-off→error→Retry verified) |
| FR14 | Brief p.2 | Must | Unread-filter empty variant | Widget tests | Done (Phase 10 widget + Phase 13 device e2e + swipe) |
| FR15 | Brief p.3 | Must | DebugFlags (failNextLoad/failNextSave/empty) | Unit tests | Done (Phase 10 — debug-only controls sheet wired to same MockDebugControls instance) |
| FR16 | Brief p.3 | Must | assets/data/notices.json (12 records) | Data validation test | Done (Phase 07) |
| FR17 | Brief p.3 | Must | easy_localization en/bn assets | Widget tests | Done (Phase 11 + Phase 13 device Bangla/English switch) |
| FR18 | Brief p.3 | Must | ThemeData light/dark token sets | Widget tests | Done (Phase 10 widget + Phase 11 tokens; visual pass pending Phase 16) |
| FR19 | Brief p.3 | Must | Architecture per MP §5–6 | Analyze + review | Done (Phase 10-13: zero stateful violations, analyze clean, architecture gate passed) |
| BF01–03 | Brief p.3 | Optional | Post-core, prioritized BF01 | — | Done (Phase 12 impl + Phase 13/16 device e2e; TalkBack activation verified, feel/speech-quality subjective) |

Official requirements are preserved verbatim above; §6 ACs and the "Planned implementation"
column are internal engineering targets, not assessment text.

Phase 07 progress note (data layer only — end-to-end status unchanged): FR01's
mock-API + repository path is implemented and unit-tested but not yet wired to UI;
FR15's deterministic failure controls exist as `MockDebugControls` (UI toggle pending);
FR19's data-layer slice is in place. FR10 implemented in Phase 08 (simulated
restart verified; actual device process-restart verification pending Phase 13).

Phase 09 progress note (state management only — end-to-end status unchanged):
FR02/FR03/FR04/FR05/FR06/FR07/FR09 state layers are implemented and unit-tested
through `noticesProvider` (filtering, derived unread count, expansion,
optimistic individual + bulk saves, targeted rollback, pending-op guards,
refresh merge, retry context). UI rendering, snackbar (FR08), skeleton (FR11),
empty/error/caught-up views (FR12–FR14) remain Pending for Phase 10+.

Phase 10 progress note (UI implemented — widget-verified, device pending):
BootstrapView replaced by NoticesView on the single `/` route. All wireframe
states render: loading skeletons (FR11), populated list, empty (FR12), error +
Retry (FR13), caught-up (FR14); filters + reactive badge (FR02), pull-to-
refresh (FR03), in-place expansion + optimistic read (FR04/FR05), bulk read
(FR06), rollback + snackbar Retry (FR07/FR08), debug controls (FR15), EN/BN +
light/dark (FR17/FR18). Phase 09 correctness review fixes applied (async
connectivity probe, read-flag merge, save-failure queue + reconcile). Remaining
device-level verification: real 5s skeleton timing, process restart, screen
recording — Phase 13; comprehensive localization/a11y refinement — Phase 11.

Phase 10.1 progress note (corrective refactor — no functional change):
mandatory strict-stateless architecture applied project-wide. Violations
found and fixed: `NoticesView` (ConsumerStatefulWidget + listenManual
effect drain → ConsumerWidget + declarative `ref.listen`),
`_DebugControlsSheet` (ConsumerStatefulWidget + setState → ConsumerWidget
+ `debugControlsRevisionProvider`), `AppSkeleton` (StatefulWidget +
AnimationController shimmer → static StatelessWidget). Automated
compliance test added; all 149 tests pass; analyze clean.

Phase 11 progress note (localization/theme/a11y refinement —
widget-verified, device pending): complete EN/BN chrome including a
preferences menu (language + system/light/dark theme via
`appThemeModeProvider`, session-scoped); all 12 bilingual notices render
per locale with expansion, temp-visible Unread cards, pending ops and
fetch counts preserved across switches (zero refetches); locale-aware
HH:mm:ss via `MaterialLocalizations`; WCAG-AA contrast tokens
(`primaryStrong`, `accentText`) + composed semantics (card label,
unread-count chip, loading/badge labels); responsive reflow — header
actions moved into the filter Wrap (fixes 360px/1.5x overflow); +10 tests
(159 cumulative) all pass; analyze/format clean; strict-stateless
compliance holds.


Phase 12 progress note (approved bonus features — all three implemented
and tested): BF01 category filters (All/Classes/Exams/General combined
with All/Unread, global unread count + Mark all read, distinct
category-empty/category-unread-empty/caught-up states with localized
reset actions, zero extra fetches). BF02 swipe read/unread via
Dismissible + accessible expanded-card button, optimistic updates,
localized snackbar Undo through the canonical mutation pipeline,
direction-aware Retry, duplicate/stale-action protection, persisted
bidirectional state with compatible migration and revision-aware GET
merge; bonus endpoint POST /notices/{id}/unread documented in MOCK_API.
BF03 optional attachment metadata (lenient mapper validation) rendered
as a display-only localized chip on 4 authored records. +34 tests
(193 cumulative) all pass; analyze/format clean; strict-stateless
compliance holds.
