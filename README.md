# Notice 101

A single-screen, bilingual (English/বাংলা) notice board built as a Flutter
assessment project. Notices load through a mock API with an intentional
5-second delay; read/unread state is applied optimistically, persisted
locally, and fully reversible — including swipe-to-toggle with Undo.

**Status: complete through Phase 14** — 209/209 automated tests passing,
`flutter analyze` clean, verified end-to-end on a physical Android device.

## Screenshot gallery

All captures are genuine device screenshots (TECNO KF8, 720×1600, and
tablet_api36 emulator for tablet shots).

### Core features

<table>
<tr>
<td width="33%"><img src="docs/screenshots/01_notice_list.png" width="100%" alt="Notice list"><br><b>Notice list</b><br>Populated list with unread badge</td>
<td width="33%"><img src="docs/screenshots/02_notice_expanded.png" width="100%" alt="Expanded notice"><br><b>Expanded notice</b><br>In-place expansion + attachment chip</td>
<td width="33%"><img src="docs/screenshots/03_optimistic_read.png" width="100%" alt="Optimistic read"><br><b>Optimistic read</b><br>Unread count updates on open (5→4)</td>
</tr>
<tr>
<td width="33%"><img src="docs/screenshots/04_rollback_retry.png" width="100%" alt="Rollback and retry"><br><b>Rollback + Retry</b><br>Deterministic save failure with snackbar</td>
<td width="33%"></td>
<td width="33%"></td>
</tr>
</table>

### Loading, empty & error states

<table>
<tr>
<td width="33%"><img src="docs/screenshots/05_loading_skeleton.png" width="100%" alt="Loading skeleton"><br><b>Loading skeleton</b><br>Placeholders during the real 5s GET</td>
<td width="33%"><img src="docs/screenshots/06_empty_state.png" width="100%" alt="Empty state"><br><b>Empty state</b><br>Debug empty-response mode</td>
<td width="33%"><img src="docs/screenshots/07_error_state.png" width="100%" alt="Error state"><br><b>Error state</b><br>Offline error + Retry</td>
</tr>
<tr>
<td width="33%"><img src="docs/screenshots/08_unread_caught_up.png" width="100%" alt="Caught up"><br><b>Caught up</b><br>"You're all caught up" state</td>
<td width="33%"></td>
<td width="33%"></td>
</tr>
</table>

### Bonus features

<table>
<tr>
<td width="33%"><img src="docs/screenshots/09_category_filter_exams.png" width="100%" alt="Category filter"><br><b>Category filter</b><br>BF01 Exams chip (BF01)</td>
<td width="33%"><img src="docs/screenshots/10_swipe_undo.png" width="100%" alt="Swipe and undo"><br><b>Swipe + Undo</b><br>BF02 bidirectional toggle</td>
<td width="33%"><img src="docs/screenshots/15_attachment_chip.png" width="100%" alt="Attachment chip"><br><b>Attachment chip</b><br>BF03 validated link chip</td>
</tr>
</table>

### Localization & themes

<table>
<tr>
<td width="33%"><img src="docs/screenshots/11_bangla_localization.png" width="100%" alt="Bangla localization"><br><b>বাংলা localization</b><br>Full Bangla UI</td>
<td width="33%"><img src="docs/screenshots/12_dark_theme.png" width="100%" alt="Dark theme"><br><b>Dark theme</b><br>Dark theme list</td>
<td width="33%"><img src="docs/screenshots/16_dark_loading_skeleton.png" width="100%" alt="Dark skeleton"><br><b>Dark skeleton</b><br>Skeleton placeholders in dark theme</td>
</tr>
</table>

### Tablet layouts (emulator)

<table>
<tr>
<td width="50%"><img src="docs/screenshots/13_tablet_portrait.png" width="100%" alt="Tablet portrait"><br><b>Tablet portrait</b><br>Responsive centered column</td>
<td width="50%"><img src="docs/screenshots/14_tablet_landscape.png" width="100%" alt="Tablet landscape"><br><b>Tablet landscape</b><br>Landscape layout</td>
</tr>
</table>

## Features

Core (FR01–FR19):

- Notices list fetched via repository → mock API (bundled JSON, real 5s GET
  delay), skeleton loading, pull-to-refresh, in-place expansion.
- All/Unread filter chips with reactive unread badge; Mark all read.
- Optimistic mark-as-read on open and bulk read, with targeted rollback,
  localized snackbar + Retry on failure, and duplicate-operation guards.
- Read state survives restart via SharedPreferences (persist-before-publish).
- Six wireframe states: loading, populated, expanded, empty, error+Retry,
  "You're all caught up".
- Debug controls (debug builds only): fail-next-load, fail-next-save,
  empty-response — deterministic, one-shot.
- English/বাংলা localization (easy_localization), light/dark/system themes,
  responsive layouts, WCAG-AA contrast tokens, semantics for screen readers.

Bonus (BF01–BF03):

- **BF01** Category filter chips (Classes / Exams / General) composed with
  the read-status filter — zero extra requests, global unread count.
- **BF02** Horizontal swipe (or expanded-card button) toggles read/unread
  bidirectionally with optimistic update, localized snackbar and **Undo**
  through the same serialized mutation pipeline. Backed by a documented
  bonus endpoint `POST /notices/{id}/unread`.
- **BF03** Optional attachment chip (name/type/validated https link,
  display-only) on suitable notices.

## Tech stack

| Layer | Choice |
|-------|--------|
| SDK | Flutter **3.50.2** (pinned via FVM, `.fvmrc`), Dart ^3.14.2 |
| State | flutter_riverpod 3.x + riverpod_annotation (codegen) |
| Routing | go_router (exactly one route) |
| Networking | dio + custom `MockHttpAdapter` (no real backend) |
| Models | freezed + json_serializable (codegen) |
| i18n | easy_localization (en/bn asset JSON) |
| Storage | shared_preferences |
| Connectivity | connectivity_plus (offline *simulation* signal) |
| UI kit | material_ui / cupertino_ui (Flutter's material/cupertino split) |

## Architecture

Feature-First Clean Architecture + MVVM, Strict Stateless UI: every
project-owned widget is `StatelessWidget`/`ConsumerWidget` (enforced by a
compliance test). One feature (`notices`) with domain / data /
presentation layers; `core/` holds theme, tokens, widgets, storage,
errors.

```mermaid
flowchart TD
    View[NoticesView<br/>ConsumerWidget] -->|watch/listen| Notifier[NoticesNotifier<br/>Riverpod Notifier]
    Notifier --> UC[Usecases<br/>Get/MarkRead/MarkUnread/MarkAll]
    UC --> Repo[NoticeRepositoryImpl]
    Repo --> DS[NoticesApiDataSource → Dio]
    DS --> Adapter[MockHttpAdapter<br/>5s GET / 500ms POST<br/>connectivity + debug flags]
    Adapter --> Assets[(assets/data/notices.json)]
    Adapter --> Store[(SharedPreferences<br/>read_ids)]
    Bootstrap[noticeBootstrapProvider<br/>dataset→mapper→store reconcile] --> Adapter
```

Key flows:

- **Read path:** adapter holds the authoritative committed read-id set;
  GET merges server flags with local intent via save/fetch sequence
  numbers plus an uncertain-commit reconcile set.
- **Mutation path:** every read/unread/bulk/undo goes through one serialized
  `_opQueue` → optimistic state → persist-before-publish → rollback on
  failure. Undo tokens carry a per-notice operation revision (ABA-safe).
- **Storage:** `read_ids` SharedPreferences key stores the *complete*
  effective read set; a missing key (first launch → dataset defaults)
  is distinguished from a stored empty set (all unread).

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full provider
graph, file map, and mutation-state machine.

## Getting started

Prerequisites: Flutter **3.50.2** via [FVM](https://fvm.app) (`fvm install`
reads `.fvmrc`), Android toolchain for device runs.

```powershell
fvm flutter pub get
dart run build_runner build --delete-conflicting-outputs   # once, and after changing annotated sources
fvm flutter run -d <device>                              # Windows/Chrome/Android
```

Code generation is required for `*.g.dart` / `*.freezed.dart` (committed
to the repo, so a fresh checkout needs no generation unless sources change).

## Mock API behavior

Four official endpoints + one documented bonus extension — all served by
`MockHttpAdapter` from the bundled dataset, never the network:

| Endpoint | Behavior |
|----------|----------|
| `GET /notices` | 200 `{server_time, notices:[…]}` after **5000 ms** |
| `GET /notices?filter=unread` | same shape, unread only |
| `POST /notices/{id}/read` | 200 `{id, is_read:true}` after 500 ms |
| `POST /notices/read-all` | 200 `{updated:n}` |
| `POST /notices/{id}/unread` *(bonus, BF02)* | 200 `{id, is_read:false}` |

Deterministic debug controls (debug builds, debug sheet in the app bar):
`failNextLoad`, `failNextSave`, `emptyResponse` — each one-shot or
toggleable, auto-resetting. Offline is simulated when
`Connectivity().checkConnectivity()` reports no interface (interface
availability, **not** guaranteed internet reachability). Full contract:
[docs/MOCK_API.md](docs/MOCK_API.md).

## Data & persistence

- `assets/data/notices.json` — exactly **12 notices**, English + Bangla
  fields; the original five starter records are preserved; 4 records carry
  fictional attachment metadata.
- Read state persists to `SharedPreferences` key `read_ids` as the complete
  effective set, written **before** the optimistic change is published —
  failed writes never persist. Missing/corrupt/obsolete data degrades
  safely (dataset defaults / ignored ids). See
  [docs/LOCAL_STORAGE.md](docs/LOCAL_STORAGE.md).

## Testing

```powershell
fvm flutter analyze
fvm flutter test                 # 209 tests: unit + widget + provider
fvm flutter test --coverage      # coverage/lcov.info
fvm flutter test integration_test/notices_e2e_test.dart -d <device>
fvm flutter test integration_test/restart_persistence_test.dart -d <device>
fvm flutter test integration_test/connectivity_subscription_test.dart -d <device>
```

**Actual results (Phase 14):** 209/209 pass; `analyze` clean; line
coverage **94.2% raw / 96.0% non-generated** (generated `*.g.dart` /
`*.freezed.dart` excluded; line coverage ≠ branch coverage). Integration
suite passed on a TECNO KF8 (Android 11): full E2E flow, in-process
restart persistence, and a real provider-chain GET. Test strategy,
coverage methodology and the Phase 13 device-defect postmortem:
[docs/TESTING.md](docs/TESTING.md); requirement→test map:
[docs/TEST_CASES.md](docs/TEST_CASES.md).

## Key decisions & trade-offs

- **Mock via Dio adapter** (not a fake repository): exercises the real
  HTTP/client stack including typed `DioException` mapping — chosen over a
  plain fake per the brief.
- **Strict Stateless UI**: all effects (snackbars, undo offers) are
  declarative `ref.listen` + FIFO queues — no widget-owned state, enforced
  by test.
- **Complete-set persistence**: storing the full effective read set (vs. a
  delta log) makes bidirectional read/unread and Undo trivially correct;
  v1 payloads were already complete sets → zero-migration upgrade.
- **Revision-aware reconciliation**: per-notice save/fetch sequence
  numbers replace OR-merging, so stale GETs can't clobber committed
  intent in either direction.
- **Session-scoped theme**: `appThemeModeProvider` is intentionally
  in-memory (YAGNI); persistence deferred.
- **`kotlin.incremental=false`** retained in `android/gradle.properties`:
  standard workaround for a Kotlin incremental-cache corruption that
  blocked all Android builds on the dev machine (see
  [docs/QUALITY_AUDIT.md](docs/QUALITY_AUDIT.md) §4).

Full rationale: [docs/TECHNICAL_DECISIONS.md](docs/TECHNICAL_DECISIONS.md).

## Intentionally excluded

Real backend/network calls, external attachment access or viewer,
additional routes/screens, push notifications, accounts/auth, crash
reporting, analytics, encrypted storage, release signing, CI/CD,
performance profiling infrastructure, and any production hardening —
all out of assessment scope.


## App identity

Display name **Notice 101** on all platforms (Android label, iOS
display name, web title/manifest, Windows/macOS/Linux window titles);
Dart package name remains otice_101. Original launcher icon: teal
notice-board mark generated by ssets/icon/generate_icon.js (canonical
1024px source: ssets/icon/notice_101_icon_1024.png) and integrated for
Android (adaptive + legacy mipmaps), iOS, macOS, Windows (.ico) and web.

## Screenshots & recording

Captured on **TECNO KF8** (Android 11, 720x1600) and **tablet_api36**
emulator (2560x1600) — genuine device captures, no mockups:

| File | Shows |
|------|-------|
| [01_notice_list](docs/screenshots/01_notice_list.png) | Populated list, unread badge |
| [02_notice_expanded](docs/screenshots/02_notice_expanded.png) | In-place expansion + attachment chip |
| [03_optimistic_read](docs/screenshots/03_optimistic_read.png) | Unread count after open (5→4) |
| [04_rollback_retry](docs/screenshots/04_rollback_retry.png) | Deterministic save failure + Retry snackbar |
| [05_loading_skeleton](docs/screenshots/05_loading_skeleton.png) | Skeleton during real 5s GET |
| [06_empty_state](docs/screenshots/06_empty_state.png) | Debug empty-response state |
| [07_error_state](docs/screenshots/07_error_state.png) | Offline error + Retry (radios off) |
| [08_unread_caught_up](docs/screenshots/08_unread_caught_up.png) | "You're all caught up" |
| [09_category_filter_exams](docs/screenshots/09_category_filter_exams.png) | BF01 category filter |
| [10_swipe_undo](docs/screenshots/10_swipe_undo.png) | BF02 swipe → "Marked as unread" + Undo |
| [11_bangla_localization](docs/screenshots/11_bangla_localization.png) | Full বাংলা UI |
| [12_dark_theme](docs/screenshots/12_dark_theme.png) | Dark theme |
| [13_tablet_portrait](docs/screenshots/13_tablet_portrait.png) / [14_tablet_landscape](docs/screenshots/14_tablet_landscape.png) | Tablet responsive (emulator) |
| [15_attachment_chip](docs/screenshots/15_attachment_chip.png) | Expanded notice with attachment chip |
| [16_dark_loading_skeleton](docs/screenshots/16_dark_loading_skeleton.png) | Skeleton placeholders in dark theme |

[Demo recording (~31s)](docs/recordings/notice_101_demo.mp4): edited
cut assembled from focused on-device clips — loading skeleton →
notice list + unread badge → All/Unread chips + reactive count →
in-place expansion + optimistic read/unread → individual save
failure → rollback → Retry snackbar → Retry success → mark-all /
bulk-failure snackbar → unread caught-up → empty state → error
state → error-recovery reload → swipe + snackbar → Bangla
localization → dark theme. Selective trims with per-segment
speed-up 1–3x (no uniform speed change); genuine footage only, no
fabricated frames.

Feature-to-timestamp map (output seconds, ±0.5s):

| Time | Feature |
|------|---------|
| 0.0–3.0 | Loading skeleton → populated list + unread badge |
| 3.0–4.8 | Notice list, All/Unread chips, reactive unread count |
| 4.8–6.8 | In-place expansion + optimistic mark-as-unread |
| 6.8–8.3 | Unread filter applied |
| 8.3–10.8 | Expanded notice + attachment chip |
| 10.8–13.05 | Individual save failure → rollback → Retry snackbar |
| 13.05–15.46 | Retry success → list restored |
| 15.46–17.46 | Mark-all-read / bulk-failure snackbar |
| 17.46–19.78 | Unread caught-up state |
| 19.78–21.61 | Empty state |
| 21.61–23.44 | Error state |
| 23.44–25.44 | Error recovery reload (skeleton → list) |
| 25.44–26.94 | Swipe → mark read + snackbar/Undo region |
| 26.94–28.94 | Bangla (বাংলা) localization |
| 28.94–30.73 | Dark theme |

The complete full-length demonstration is preserved at
[notice_101_full_demo.mp4](docs/recordings/notice_101_full_demo.mp4)
(~853s): the original 174.9s unedited capture followed by appended
focused clips covering every feature beat (fail-save rollback/Retry,
mark-all-read, bulk failure, caught-up, empty/error/recovery,
pull-to-refresh, restart persistence, Bangla, dark theme,
preferences). Honest coverage note: 30 seconds cannot show every
feature at readable pace — pull-to-refresh, restart persistence,
system-theme option, deterministic mock controls, category
filtering and a dedicated Undo beat are visible in the
full-length demo, automated + device-verified tests and
screenshots, but are not all discernible in the 30s cut. Human
playback review of both videos is recommended. The DEBUG banner
is suppressed via debugShowCheckedModeBanner: false.

## Known limitations & pending verification

- **Verified on device (Phase 16):** cold-process kill/relaunch
  persistence (committed state survives; failed optimistic changes do
  not), radio-off offline → error → reconnect → Retry, physical
  pull-to-refresh, TalkBack traversal + double-tap activation of the
  accessible read/unread alternative, swipe/Undo/Retry, EN/BN, dark
  theme, tablet portrait/landscape.
- **Still manual:** swipe *feel* judgment, TalkBack speech
  quality, and wireframe/visual fidelity review (screenshots captured;
  human comparison against the brief's wireframes pending).

- Pull-to-refresh gesture was flaky under the device test harness; the
  refresh code path is verified on device and the gesture in widget tests.
- In-process restart persistence is verified; SharedPreferences writes do
  not survive across separate `flutter test` process runs (harness wipes
  app data per run).
- Theme preference is session-scoped by design.
- See [docs/QUALITY_AUDIT.md](docs/QUALITY_AUDIT.md) §8 for the full list.

## AI usage

This project was developed with AI assistance (Devin) across all phases —
prompted planning, implementation, debugging (including a real on-device
connectivity defect found by the Phase 13 integration suite), testing and
documentation. Every phase prompt and its actual outcome is recorded
verbatim in [docs/AI_USAGE_LOG.md](docs/AI_USAGE_LOG.md). Historical gaps:
early-phase prompts predate the logging convention; outcomes are recorded
from Phase 07 onward.

## Documentation

| Doc | Contents |
|-----|----------|
| [REQUIREMENTS.md](docs/REQUIREMENTS.md) | FR01–FR19 + BF01–BF03 traceability matrix |
| [PROJECT_ANALYSIS.md](docs/PROJECT_ANALYSIS.md) | Brief analysis, risks, phase status notes |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layers, provider graph, file map, data/mutation flows |
| [DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | Color/spacing/typography tokens, themes, a11y |
| [MOCK_API.md](docs/MOCK_API.md) | Endpoint contracts, delays, debug controls, failures |
| [LOCAL_STORAGE.md](docs/LOCAL_STORAGE.md) | Schema, semantics, migration, failure handling |
| [TECHNICAL_DECISIONS.md](docs/TECHNICAL_DECISIONS.md) | Decision log with rationale per phase |
| [TESTING.md](docs/TESTING.md) | Test strategy, commands, coverage, device results |
| [TEST_CASES.md](docs/TEST_CASES.md) | Requirement → test mapping |
| [QUALITY_AUDIT.md](docs/QUALITY_AUDIT.md) | Phase 14 audit findings, security, build config |
| [AI_USAGE_LOG.md](docs/AI_USAGE_LOG.md) | Verbatim phase prompts + outcomes |
