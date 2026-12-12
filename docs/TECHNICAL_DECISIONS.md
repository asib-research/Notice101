# Notice 101 — Technical Decisions

Decisions below are **approved project interpretations** of the assessment, not verbatim
official requirements. Items marked PENDING await Phase 03 architecture planning.

## Approved interpretations (Phase 02)

| # | Decision | Rationale |
|---|----------|-----------|
| TD-01 | Mock GET delay = **5 seconds**; POST delay = **500 ms** | States section explicitly requires 5s loading visibility; Mock API section says "about half a second". Split resolves the brief's internal inconsistency: slow reads make skeletons verifiable, fast writes keep optimistic UX snappy. |
| TD-02 | Dataset = supplied n_001–n_005 preserved + **7 authored fictional records** (12 total) | Brief requires 12 notices but embeds only 5 as a sample. New records match schema/categories; deterministic read/unread mix. |
| TD-03 | Correct **only confirmed extraction artifacts** in supplied Bangla strings | PDF font subsetting garbled conjuncts in extraction; actual PDF text is authoritative where legible. Each correction documented here at implementation time. |
| TD-04 | Mock transport is **connectivity-aware** | Brief's error state is triggered by "turn off the internet"; a connectivity_plus check in the mock layer produces a realistic offline failure that recovers on Retry. |
| TD-05 | **Deterministic one-shot failures** via debug flags: fail-next-load, fail-next-save, empty-response | Brief: "no random errors: a small debug switch makes the next load or save fail once". Flags reset after consumption; exposed via unobtrusive debug UI outside normal UX. |
| TD-06 | Category filter chips (BF01) prioritized **after** mandatory functionality | They appear in the wireframe but are officially optional; core FRs take precedence. |
| TD-07 | **Single-screen scope**; expansion in place; go_router present but only root route | Official: "no separate detail screen". Router retained for compliance/future navigation. |

## Resolved in Phase 03 (see ARCHITECTURE.md / MOCK_API.md / LOCAL_STORAGE.md)

- `published_at`: time-only `HH:mm:ss` preserved raw; displayed via localized `DateFormat.Hm()`; list keeps asset order (no sort). → MOCK_API.md §6
- Persistence: SharedPreferences key `notice_101.read_ids.v1`, JSON `{read_ids:[…]}`; hydrated once at bootstrap into mock memory; writes only after successful POST. → LOCAL_STORAGE.md
- Concurrency: `pendingOps` map + per-notice `lastOpSeq`; rollback restores only ids whose optimistic value is still current and not superseded by a newer commit; refresh merges around pending ops; stale GETs discarded by epoch counter. → ARCHITECTURE.md §7
- Unread-filter expansion (REVISED Phase 04): expanded read notice temporarily retained in Unread list until collapsed/filtered away; derived visibility overlay, no duplicated read state. → ARCHITECTURE.md §7
- Architecture finalized: file tree, provider graph, mock adapter, failure taxonomy in ARCHITECTURE.md.
- `material_ui` CORRECTION (Phase 04): initially flagged as stray dependency — analysis
  proved it is REQUIRED. Flutter 3.50.2 deprecates `package:flutter/material.dart` in
  favor of `package:material_ui/material_ui.dart` (deprecated after v3.47.0-pre). All UI
  code must import material_ui. Dependency retained at 1.13.0.
- Dependency versions RESOLVED (Phase 04): see ARCHITECTURE.md §3a — riverpod 3.5.0 /
  riverpod_annotation 4.0.8 / riverpod_generator 4.0.10, go_router 18.2.0, dio 5.11.1,
  freezed 4.0.3 / freezed_annotation 3.1.0, json_serializable 6.15.2 /
  json_annotation 4.12.0, easy_localization 3.0.8, shared_preferences 2.5.6,
  connectivity_plus 7.3.2, build_runner 2.17.1, mocktail 1.0.5.
- FVM pinned: `.fvmrc` → Flutter 3.50.2; `fvm flutter/dart` verified working via
  Windows-native cmd.exe. Git branch renamed `master` → `main` (unborn HEAD).

- Phase 05 additions: `flutter_localizations` (sdk) + `cupertino_ui` 1.1.8 added —
  required MaterialApp localization delegates so `bn` is supported (bn widget test
  failed without them). `material_ui` migration verified against installed package:
  it IS the relocated Material library (exports full material API + Icons +
  GlobalMaterialLocalizations), not a third-party substitute.
- Phase 05 implementation notes: tokens live in `core/constants` (AppSpace/AppRadii/
  AppIconSizes/AppLayout) + `core/theme` (AppColors official palette, AppThemeExtension
  for semantic colors, AppTextTheme); `Result`/`Failure` sealed types implemented in
  `core/errors`; `appRouterProvider` is a plain Provider until codegen phase;
  BootstrapView is the temporary `/` surface until Phase 10.

- Phase 06 domain decisions: entity is a hand-written immutable class (not freezed) —
  avoids codegen in pure-Dart layer; `copyWith(isRead)` is the only transition;
  `ValidationFailure` added for empty-id guard; `unreadOnly` bool on fetch contract
  mirrors the `?filter=unread` endpoint; use cases are thin constructor-injected
  wrappers (justified: single rule location, no generic base class).

## Still pending

- Attachment field (`attachment_url`) — only if BF03 approved in Phase 12.

## Phase 04 actions — COMPLETED

- `.fvmrc` pinned to Flutter 3.50.2; `fvm flutter/dart` verified via cmd.exe.
- `material_ui` investigated and RETAINED — required by Flutter 3.50.2 (see correction above).
- Windows-native commands used throughout.
- Git branch renamed `master` → `main` (unborn HEAD, no commits).
