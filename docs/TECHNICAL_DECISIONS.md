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

- Phase 07 decisions: dataset authored as `{"notices":[...]}` matching the brief's
  embedded schema; 7 new notices n_006–n_012 → 5 unread/7 read; n_003 title_bn
  reconstructed as "পরীক্ষার টিয়ার" — UNCERTAIN (extraction too degraded), flagged
  for human review in MOCK_API.md §5. `read-all` `updated` count = notices that
  transitioned unread→read (0 on repeat). Adapter connectivity is an injectable
  `bool Function()` probe — simulates offline only, does not prove reachability.
  Repository resolves markNoticeRead entity via `adapter.noticeById` (no extra
  GET, no duplicate cache). `initialReadIds` ctor param is the Phase 08
  persistence seam. Read flags are in-memory only until Phase 08.

- Phase 08 decisions: persistence lives INSIDE MockHttpAdapter (not repository)
  so the candidate read-id set is persisted BEFORE in-memory publish — storage
  failure returns HTTP 500 `storage_failure` → `StorageFailure`, memory
  unchanged. Mutations serialized via adapter `_mutationQueue` (read-modify-
  write can't lose updates). Storage schema `{"read_ids":[sorted ids]}` under
  `notice_101.read_ids.v1`. Corrupt payloads → ParseFailure (NOT self-healing —
  supersedes earlier LOCAL_STORAGE draft). `loadNoticeBootstrap` in
  `data/notice_runtime.dart` is the Phase 09 composition seam (dataset validate
  → store read → obsolete-id reconcile → initialReadIds). Cancellation after
  durable commit is NOT rolled back (documented; no crash-atomicity claimed).

## Still pending

- Attachment field (`attachment_url`) — only if BF03 approved in Phase 12.

## Phase 04 actions — COMPLETED

- `.fvmrc` pinned to Flutter 3.50.2; `fvm flutter/dart` verified via cmd.exe.
- `material_ui` investigated and RETAINED — required by Flutter 3.50.2 (see correction above).
- Windows-native commands used throughout.
- Git branch renamed `master` → `main` (unborn HEAD, no commits).
- Phase 09 decisions: `NoticesUiState` is a hand-written immutable value type
  (same convention as the domain entity — avoids freezed codegen for a
  presentation model already fully covered by `copyWith`); filter and
  expanded ids live INSIDE the state rather than separate providers (SSOT —
  one rebuild surface, no split-state sync). Save mutations are serialized
  through a single `_opQueue` future chain in the notifier — this SUBSUMES
  the earlier sketched per-id `lastOpSeq` guards (snapshots can't overlap,
  so targeted rollback is trivially safe) and mirrors the adapter's own
  `_mutationQueue`; chosen over finer-grained concurrency because at 12
  notices ordering costs nothing and correctness is easier to reason about.
  `pendingOps` is a `Set<String>` of `read:<id>`/`bulk` keys — sufficient
  because each key maps to exactly one in-flight-or-queued op. Save failures
  surface as `SaveFailureInfo` (typed retry context), never raw errors;
  `consumeSaveFailure()` is the explicit one-time-effect acknowledgement for
  Phase 10/11 snackbar wiring. `retryLoad` invalidates
  `noticeRepositoryProvider` when the infrastructure chain itself failed
  (`_repo == null`), rebuilding hydration→adapter→repo; otherwise it refetches.
  `_fetchInFlight` dedupes overlapping GETs (refresh during initial load is a
  no-op); `_fetchEpoch` is kept as a cheap defensive guard. Connectivity probe
  calls `Connectivity().checkConnectivity()` directly per request (Phase 13 —
  the StreamProvider approach was removed after a real on-device hang where
  `.future` never completed without an active listener). Debug controls
  are exposed via `debugFlagsProvider` returning the SAME `MockDebugControls`
  instance injected into the adapter (identity-tested); release UI gating
  deferred to Phase 10/11.

- Phase 10 decisions: correctness review fixes kept minimal per mandate —
  (a) `MockHttpAdapter.isOnline` became `FutureOr<bool>` so the adapter
  awaits the connectivity stream's FIRST event before the initial GET,
  closing the offline-start race without changing the provider graph;
  (b) `_mergeReadFlags` OR-merges so a stale GET response cannot clear
  flags committed after it started; (c) single `saveFailure` became a
  `saveFailures` FIFO queue of `SaveFailureInfo` so multiple failed ops
  each keep their retry context and one-time snackbar effects stay
  associated; `consumeSaveFailure()` pops the head;
  `retrySave([SaveFailureInfo?])` targets a specific context;
  (d) `_reconcileAfterSaveFailure()` schedules one follow-up fetch when a
  save fails near a commit boundary so uncertain commits reconcile against
  authoritative state instead of blindly rolling back. UI: `NoticesView`
  is a `ConsumerStatefulWidget` (legitimate lifecycle: a
  `listenManual` subscription drains the one-time save-failure effect
  queue and dedupes refresh-error snackbars); all other widgets are
  stateless `ConsumerWidget`s. `MockDebugControls` moved to `core/debug/`
  so presentation can reach the shared instance without importing
  data-layer files; debug surface is a `kDebugMode`-gated
  `DebugMockControlsButton` opening a bottom sheet — never a route,
  shrinks to nothing in release. Time formatting uses
  `MaterialLocalizations.formatTimeOfDay` on parsed HH:mm:ss — locale-aware
  without adding intl as a direct dependency. Skeleton uses `AppSkeleton`
  honoring reduced-motion via `MediaQuery`. Test infrastructure:
  `FileSyncAssetLoader` (sync file reads) fixes EasyLocalization asset
  loading across repeated testWidgets mounts; app-shell tests prime the
  notices asset cache via `runAsync` + `rootBundle.loadString` because
  the platform `flutter/assets` reply is unreliable on second mounts in a
  test isolate. No new dependencies.

- Phase 10.1 decisions (owner mandate — strict stateless UI, supersedes all
  earlier stateful-widget exceptions): (a) `NoticesView` became a
  `ConsumerWidget`; the `listenManual` + `_presentingSaveFailure`/
  `_presentedLoadFailure` widget bookkeeping was replaced by declarative
  `ref.listen(noticesProvider, …)` inside `build`. Save failures are
  detected by identity-diffing `next.saveFailures` against
  `previous.saveFailures` — entries absent from the previous state are
  presented once each, then consumed via `consumeSaveFailure()`;
  ScaffoldMessenger's built-in snackbar queue preserves FIFO ordering, so
  the manual `.closed.whenComplete` serialization was unnecessary.
  Load/refresh failures dedupe by `identical(loadFailure)` comparison
  against the previous state — a new failure instance re-presents, an
  identical re-emission does not. Retry closures capture the exact
  `SaveFailureInfo`, unchanged. (b) `_DebugControlsSheet` became a
  `ConsumerWidget`; `MockDebugControls` stays a plain mutable flags
  object owned by `mockDebugControlsProvider`, and a new generated
  `debugControlsRevisionProvider` (`Notifier<int>`) is bumped after each
  mutation so the sheet rebuilds — chosen over converting controls to
  immutable reactive state because the adapter reads the same instance
  synchronously. (c) `AppSkeleton` shimmer was removed entirely — the
  assessment requires placeholders, not animation, and a static
  `skeletonBase` container satisfies reduced-motion trivially; no
  controller was moved into Riverpod (explicitly discouraged by the
  mandate). (d) Enforcement:
  `test/architecture/stateless_ui_compliance_test.dart` strips comments
  and string literals, then regex-scans all project-owned `lib/**`
  (excluding `.g.dart`/`.freezed.dart`) for prohibited declarations,
  subclasses, `setState`, lifecycle hooks, ticker mixins, widget-owned
  controllers/subscriptions, and `listenManual`; documented as a
  regex guard combined with manual review, not a completeness proof.

- Phase 11 decisions (localization/theme/a11y refinement):
  (a) Theme preference is a session-scoped keepAlive `Notifier<ThemeMode>`
  (`appThemeModeProvider`) watched by `MaterialApp.router.themeMode` —
  persistence deliberately omitted (YAGNI; read-state storage is never
  mixed with UI preferences); switching rebuilds the theme only, never
  the notice runtime or repository. (b) Language switching reuses
  EasyLocalization `context.setLocale` — no duplicate locale state in
  Riverpod. (c) One compact `AppPreferencesMenu` (tune-icon popup) inside
  the filter `Wrap` serves both preferences — least intrusive control,
  no new route. (d) Header actions moved into the filter `Wrap` after a
  measured 6.3px overflow at 360px/1.5x text — reflow beats breakpoint
  logic. (e) Accessibility tokens: `primaryStrong`/`accentText` chosen
  by WCAG ratio computation and locked by
  `test/core/theme/contrast_test.dart`; card semantics are composed into
  a single labeled button node with an `ExcludeSemantics` header (no
  duplicate announcements); the Unread chip uses
  `AppFilterChip.semanticLabel` because FilterChip swallows
  avatar-descendant semantics. (f) `intl` remains indirect-only —
  `MaterialLocalizations.formatTimeOfDay` covers locale-aware time.
  (g) Widget-test harness extracted to `test/helpers/pump_view.dart`
  (themeMode-aware MaterialApp, optional textScale override).


- Phase 12 decisions (approved bonus features):
  (a) Category filter is a second independent dimension
  (`selectedCategory`) composed inside `visibleNotices` — NOT a new
  `NoticeFilter` variant — keeping read-status semantics, temporary
  Unread retention, and caught-up derivation untouched; global
  unreadCount/Mark-all-read unchanged per spec. (b) Read state is now a
  bidirectional SET, not a monotonic flag list: the persisted
  `read_ids` array already stored the complete effective set, so the
  ONLY schema-level change is distinguishing missing-key (null ⇒
  dataset defaults) from stored-empty (⇒ all unread); v1 data migrates
  unchanged. (c) The mock gained ONE documented bonus endpoint
  `POST /notices/{id}/unread`; the four official endpoints, ordering,
  delays, one-shot failures, serialization and persist-before-publish
  are untouched. (d) OR-merge replaced by revision-aware merge:
  `_saveSeq` (incremented per committed save) vs `_fetchSaveSeq`
  (snapshot at GET issue) detects save/GET races; `_uncertainIds`
  marks failed ops whose commit outcome is unknown so the reconcile
  fetch applies server truth in BOTH directions — preserving the
  Phase 09 lost-response recovery without monotonic assumptions.
  (e) Undo is a first-class token (`UndoInfo`: restoreIsRead +
  expectedCurrent) through the SAME serialized op queue — undo conflicts
  resolve first-come-first-served; a token is stale when the notice's
  flag no longer equals expectedCurrent (covers subsequent individual,
  bulk, or gesture mutations) and is also rejected while any op covers
  the id. (f) Swipe uses `Dismissible` with `confirmDismiss` always
  false — the card never leaves the tree (no deletion/dismissal);
  horizontal both directions toggle; tap-to-expand and vertical scroll
  preserved; the expanded-card IconButton is the accessible alternative.
  (g) Attachment metadata is lenient: DTO carries raw `Object?`, the
  mapper validates (name non-empty + type in {pdf,image,doc}) and
  degrades ANY malformed payload to null — a bad attachment can never
  break notice loading; chip is display-only (no InkWell/action
  affordance). (h) SaveFailureInfo gained `targetIsRead` so Retry
  replays the exact failed direction; bulk remains read-only.
