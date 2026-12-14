# Notice 101 — Project Analysis

## 1. Functional Analysis

Single-screen notice board. One primary view (`NoticesView`) renders a header, filter chips,
and a scrollable list of notice cards. All state lives in Riverpod providers; the view is a
declarative `ConsumerWidget` tree reacting to immutable state.

### User interaction flows

**Initial load (cold start)**
1. App boots → bootstrap wires providers → notices provider triggers `GET /notices`.
2. Mock transport delays ~5s → skeleton rows visible entire time (FR11).
3. Response hydrates read flags already persisted locally → merged authoritative state.
4. List renders; unread badge = derived count of `is_read == false`.

**Open a notice (FR04/FR05)**
1. Tap card → id added to expanded set (in-place expansion, animated).
2. If notice is unread: snapshot previous read-state → optimistic `is_read = true` →
   unread count decrements instantly → `POST /notices/{id}/read` (~500ms).
3. Success → commit (persist flag). Failure → restore snapshot, remove "New" badge state,
   show snackbar with Retry (FR07/FR08). Already-read notices never re-save.

**Mark all read (FR06)**
Same pattern at bulk level: snapshot all unread ids → set all read → single
`POST /notices/read-all` → commit persists all flags → failure restores everything.

**Pull-to-refresh (FR03)**
`GET /notices` again; read flags stay authoritative in mock memory + persisted store;
refresh during pending saves must not lose in-flight optimistic state (see §4).

**Filters (FR02, BF01)**
All / Unread (+ optional categories). Filtering is derived, never mutates source list.
Unread filter with zero unread → caught-up empty variant (FR14).

**States (FR11–FR14)**
Loading (skeletons), Empty (debug empty response), Error (offline/forced failure + Retry),
Caught-up (unread filter, no unread). Content group centered under header.

## 2. Mock API Contract Analysis

| Call | Returns | Semantics |
|------|---------|-----------|
| `GET /notices` | `200 {server_time, notices:[…]}` | All notices; read flags reflect in-memory + hydrated persisted state |
| `GET /notices?filter=unread` | same shape | Only `is_read:false` |
| `POST /notices/{id}/read` | `200 {id, is_read:true}` | Marks one notice read |
| `POST /notices/read-all` | `200 {updated:<count>}` | Marks all read |

Implementation: Dio instance with a custom `HttpClientAdapter` (or interceptor) serving
`assets/data/notices.json`. In-memory read-flag map initialized from persisted store at
startup; every successful POST mutates it so subsequent GETs reflect it. Bundled JSON is
never mutated at runtime.

Delays (approved interpretation, TECHNICAL_DECISIONS.md): GET ≈5s, POST ≈500ms.

### Dataset
12 fictional bilingual records: preserve supplied n_001–n_005 (semantics intact; only
confirmed extraction artifacts corrected) + 7 authored records. Deterministic read/unread
distribution. `published_at` is time-only (`HH:mm:ss`) — display normalization decided in
Phase 03/11 and documented.

## 3. Edge Cases & Scenarios

- **Double tap / repeat Retry**: pending-operation guard per notice id and per bulk op;
  taps while a save is in flight are ignored (FR09).
- **Concurrent individual saves**: multiple cards may save independently; each keeps its
  own snapshot; rollback restores only its own affected ids (FR07 "preserve unrelated
  successful operations").
- **Individual vs bulk conflict**: bulk snapshot taken before individual commit must not
  resurrect a notice that an individual save already marked read — merge strategy:
  bulk rollback restores only ids still matching its snapshot expectation, or re-reads
  authoritative state before applying rollback (decide in Phase 09, test).
- **Refresh during pending saves**: GET response must merge with in-flight optimistic
  flags; server truth cannot overwrite a pending local change without reconciliation.
- **Stale responses**: request sequencing/epoch guard so an older GET cannot clobber a
  newer state (pull-to-refresh spam, retry races).
- **Provider disposal**: async completions after dispose must not write state.
- **Restart mid-operation**: only *successful* saves persist; in-flight ops never persist.
- **Unread filter + mark read** (REVISED Phase 04): opening an unread notice expands it
  and optimistically marks it read, but the expanded card is temporarily retained in
  the Unread list so its body stays readable; it leaves on collapse or filter change.
  Caught-up state requires zero unread AND no temporarily visible cards (FR14).
- **Obsolete persisted ids**: flags for ids no longer in dataset are ignored safely.
- **Storage failure**: explicit handling; optimistic UI still works for session, persistence
  failure surfaced via snackbar/log without crashing (no silent swallow).
- **Locale/text scaling**: long Bangla strings, large text scale, small screens — chips wrap,
  cards flex, no overflow.
- **Landscape/tablet**: centered max-width content column; no layout breakage.

## 4. Risks & Constraints

| Risk | Mitigation |
|------|-----------|
| 5s delay makes every manual test slow | Debug controls + integration tests with fake/short delays where legitimate; document demonstration flow |
| OCR-only wireframe review | Flagged for human visual review; screenshots in Phase 16 compared against PDF |
| Bangla extraction artifacts in supplied JSON | Correct only confirmed artifacts; document each correction in TECHNICAL_DECISIONS |
| Riverpod codegen on Windows/WSL | Windows-native `dart run build_runner build` (Phase 04 note) |
| FVM shim produced no output in agent shell | Use PATH flutter (=FVM 3.50.2); verify `fvm` in Phase 04 |
| `material_ui` stray dependency in pubspec | Verify usage, remove in Phase 04 with approval |
| Concurrency bugs in optimistic updates | Dedicated unit tests for each scenario in §3 before UI work |

## 5. Acceptance Scenarios (test mapping)

See REQUIREMENTS.md §7 RTM. Key scenarios: cold-load skeleton timing, open→read→persist,
failed individual save rollback+retry, failed bulk rollback, offline→retry recovery,
forced one-shot load failure, empty dataset, caught-up state, locale/theme toggles,
restart persistence, double-tap suppression, refresh-while-saving.

## 6. Phase Status Note (Phase 10)

All §1 flows and §3 edge cases are now implemented and widget/unit-tested:
skeleton timing, expansion+optimistic read, individual/bulk rollback+Retry,
offline/error recovery path, empty/caught-up variants, EN/BN + light/dark
rendering, double-tap suppression, refresh guards. Phase 09 correctness review
items (offline-start race, stale-GET flag clobber, uncertain-commit reconcile,
per-op retry contexts, temp-visible leak) are fixed and regression-tested.
Outstanding: on-device verification of real 5s timing, process-restart
persistence, screen recording (Phase 13); comprehensive localization,
theme-switching UX and accessibility refinement (Phase 11); human visual
review against wireframes (Phase 16).

Phase 11 update: locale/theme switching is now exercised
end-to-end in widget tests — EN<->BN via the preferences menu preserves
expansion, temp-visible Unread cards, pending operations and fetch counts;
system/light/dark theme modes verified; semantics and WCAG contrast
covered by dedicated tests; responsive surfaces (small phone, tablet,
landscape, 1.5x text, long Bangla content) verified overflow-free.
Still outstanding: real-device screen-reader and visual verification
(Phase 16); on-device skeleton timing, restart persistence and screen
recording (Phase 13).


Phase 12 update: all three approved bonus features are implemented and
covered by 34 new tests (193 cumulative, all passing). BF01 category
chips compose with All/Unread inside derived state — no new fetches,
count stays global, empty states distinguished. BF02 introduces
bidirectional read/unread end-to-end: bonus mock endpoint, persisted
complete-set semantics (missing vs empty distinguished), revision-aware
GET merge replacing the monotonic OR-merge, direction-aware Retry, and
Undo tokens with stale-action protection through the canonical pipeline.
BF03 adds optional, leniently-validated attachment metadata rendered as
a display-only chip. Outstanding: on-device verification (Phase 13),
visual/wireframe review (Phase 16); device-level swipe/undo feel and
screen-reader gesture-alternative verification remain device-pending.

Phase 13 update: comprehensive testing phase complete. Phase 12
correctness gate found and fixed one real device defect — the mock
adapter's isOnline probe read connectivityProvider.future, which never
completed because the StreamProvider had no active listener; probe now
calls Connectivity().checkConnectivity() directly (provider removed).
Undo ABA protection added via per-notice operation revisions;
reconciliation verified for uncertain commits racing newer saves in
both directions; attachment contract extended with validated link
metadata (display-only preserved). Automated suite: 204 tests pass,
0 failures; raw line coverage 93.1% (1322/1420), non-generated 94.8%
(1161/1225) — just under the 95% internal target; remaining gaps are
concentrated in notifier error branches and theme/skeleton widgets.
Integration suite on TECNO KF8 (Android 11): notices_e2e (1 test —
initial load, pull-to-refresh, mark-all-read, swipe+undo, empty-state
switch, caught-up, EN/BN spot checks), restart_persistence (2 tests —
committed read state survives in-process restart), connectivity_
subscription (1 test — real GET through provider chain on device).
All integration tests PASS. FR01-FR19 + BF01-BF03 now marked Done in
REQUIREMENTS.md; remaining pending items are Phase 16 visual/screen-
reader review only.
