# Notice 101 — Architecture

Feature-First Clean Architecture, MVVM-style presentation, Riverpod codegen.
Dependency direction: **Presentation → Domain ← Data**. Composition wiring lives in
`lib/app/` only. Status: finalized plan (Phase 03); implementation pending later phases.

## 1. Layer Responsibilities

| Layer | Contains | May depend on |
|-------|----------|---------------|
| Presentation | Views, widgets, Notifiers, immutable UI state | Domain contracts only (+ Flutter, Riverpod, easy_localization, theme) |
| Domain | Entities, repository contracts, use cases, `Failure` types, `Result` | Dart core only — no Flutter/Riverpod/Dio/storage imports |
| Data | Freezed DTOs, mappers, Dio mock adapter, asset loading, SharedPreferences store, repository impl | Domain + Dio/shared_preferences/connectivity_plus |
| Composition (`app/`) | Bootstrap, generated providers, router, theme/locale wiring | All layers (only place that may) |

Patterns: Repository (contract/impl), MVVM (Notifier≈ViewModel), Mapper (DTO↔entity),
Adapter (Dio `HttpClientAdapter` mock transport), reactive Observer (Riverpod streams/
notifiers). Factory avoided — not justified.

## 2. Application Bootstrap & Composition Root

`lib/main.dart` → `bootstrap()` (`lib/app/bootstrap.dart`):
1. `WidgetsFlutterBinding.ensureInitialized()`
2. `EasyLocalization.ensureInitialized()`
3. Load persisted read flags → produce `initialReadIds`
4. `runApp(ProviderScope(overrides:[...]), child: Notice101App())`

Overrides inject: `sharedPreferencesProvider`, `initialReadIdsProvider`,
`debugFlagsProvider` (debug builds) via connectivity_plus. Everything else resolves
through generated providers — no manual singletons.

`lib/app/app.dart`: `MaterialApp.router` + `EasyLocalization` wrapper + themeMode.
`lib/app/routes/app_router.dart`: GoRouter with single route `/` → `NoticesView`.

## 3. Complete File Tree (proposed)

```text
assets/
├── data/notices.json                  # 12 bilingual notices (FR16)
└── translations/{en,bn}.json          # synchronized easy_localization keys

lib/
├── main.dart                          # entry → bootstrap()
├── app/
│   ├── app.dart                       # MaterialApp.router + EasyLocalization + theme
│   ├── bootstrap.dart                 # binding, locale init, prefs hydration, ProviderScope
│   ├── providers/
│   │   ├── app_providers.dart         # @Riverpod generated: prefs, dio, api, repo, usecases
│   │   └── debug_flags_provider.dart  # @riverpod Notifier: failNextLoad/failNextSave/empty
│   └── routes/
│       └── app_router.dart            # GoRouter: '/' → NoticesView (only route)
├── core/
│   ├── constants/
│   │   ├── app_constants.dart         # storage keys, asset paths, delays, breakpoints
│   │   └── app_spacing.dart           # spacing/radii/icon-size tokens (4pt grid)
│   ├── errors/
│   │   ├── failures.dart              # sealed Failure: Network/Server/Storage/Parse/Unknown
│   │   └── result.dart                # sealed Result<T> {Success,Failure} — no fpdart dep
│   ├── extensions/
│   │   ├── context_extensions.dart    # theme/textScaler helpers
│   │   └── string_extensions.dart     # e.g. safe parsing helpers (only if used)
│   ├── localization/
│   │   └── locale_keys.dart           # const key names matching en/bn.json (optional)
│   ├── network/
│   ├── responsive/
│   │   └── responsive.dart            # breakpoints + centered max-width container helper
│   ├── storage/
│   │   └── read_state_store.dart      # SharedPreferences read-flag persistence (schema §5)
│   ├── theme/
│   │   ├── app_theme.dart             # lightTheme()/darkTheme() builders
│   │   ├── app_colors.dart            # palette constants → ColorScheme mapping
│   │   └── app_text_theme.dart        # TextTheme + BN/EN font fallback notes
│   └── widgets/
│       ├── app_button.dart            # primary/teal button used by Retry, Mark all read
│       ├── app_filter_chip.dart       # selected/unselected chip styles
│       ├── app_empty_state.dart       # icon-circle + heading + supporting text (E/G states)
│       ├── app_error_state.dart       # pale-red circle + warning + Retry (F state)
│       ├── app_snackbar.dart          # dark snackbar + Retry action helper (C state)
│       ├── app_skeleton.dart          # shimmer/base box primitive
│       └── responsive_container.dart  # max-width centering for tablets/landscape
└── features/notices/
    ├── data/
    │   ├── datasources/
    │   │   ├── mock_http_adapter.dart # Dio HttpClientAdapter: routes, delays, failures
    │   │   └── notices_api_data_source.dart # typed calls → DTOs (uses Dio)
    │   ├── models/
    │   │   ├── notice_dto.dart        # freezed + json_serializable (FR16 fields)
    │   │   └── api_responses.dart     # NoticesResponse/ReadResponse/ReadAllResponse DTOs
    │   ├── mappers/
    │   │   └── notice_mapper.dart     # NoticeDto → domain Notice
    │   └── repositories/
    │       └── notice_repository_impl.dart # implements domain contract; owns persistence writes
    ├── domain/
    │   ├── entities/
    │   │   ├── notice.dart            # freezed entity: id, category, titles, bodies,
    │   │   │                          #   publishedAt, isRead, attachmentUrl?
    │   │   └── notice_category.dart   # enum {classes, exams, general} (+extensible)
    │   ├── repositories/
    │   │   └── notice_repository.dart # abstract contract: fetch/markRead/markAllRead
    │   └── usecases/
    │       ├── get_notices.dart       # fetch + unreadOnly flag
    │       ├── mark_notice_read.dart
    │       └── mark_all_notices_read.dart
    └── presentation/
        ├── states/
        │   ├── notices_state.dart     # immutable UI state (freezed or plain immutable)
        │   └── notice_filter.dart     # sealed: All | Unread | Category(NoticeCategory)
        ├── viewmodels/
        │   ├── notices_notifier.dart  # @riverpod Notifier — authoritative list + ops
        │   ├── notice_filter_notifier.dart
        │   └── expanded_notices_notifier.dart
        ├── widgets/
        │   ├── notice_card.dart       # collapsed row + expansion host
        │   ├── notice_filter_bar.dart # chips row incl. unread badge
        │   ├── notice_category_icon.dart
        │   ├── notice_expanded_content.dart
        │   └── notice_list_skeleton.dart
        └── views/notices/
            ├── notices_view.dart      # screen composition (all 7 visual states)
            └── widgets/
                ├── notices_header.dart
                └── debug_flags_panel.dart  # unobtrusive dev-only toggles (FR15 demo)

test/                                    # mirrors lib/ structure
├── core/...                             # result, failures, store, mapper-adjacent tests
├── features/notices/
│   ├── data/...                         # adapter contract, DTO mapping, repository impl
│   ├── domain/...                       # entity/usecase rules
│   └── presentation/...                 # notifier unit tests, widget tests per state
└── helpers/                             # pumpApp, fake datasources, overrides

integration_test/
└── notices_flow_test.dart               # real 5s skeleton, refresh, read flows, restart

docs/                                    # this documentation set + screenshots/
```

Files are created only when their phase arrives — no empty dirs/placeholders now.

## 3a. Dependency Matrix (resolved Phase 04 — Flutter 3.50.2 / Dart 3.14.2)

| Package | Class | Version | Responsibility |
|---------|-------|---------|----------------|
| flutter_riverpod | mandatory runtime | 3.5.0 | State management + DI |
| riverpod_annotation | mandatory runtime* | 4.0.8 | Provider codegen annotations (*also needed at compile time) |
| riverpod_generator | mandatory dev | 4.0.10 | Generates providers |
| go_router | mandatory runtime | 18.2.0 | Single-route navigation |
| dio | mandatory runtime | 5.11.1 | HTTP client for mock transport |
| freezed_annotation | mandatory runtime | 3.1.0 | Freezed annotations |
| freezed | mandatory dev | 4.0.3 | Immutable codegen |
| json_annotation | mandatory runtime | 4.12.0 | JSON annotations |
| json_serializable | mandatory dev | 6.15.2 | DTO JSON codegen |
| build_runner | mandatory dev | 2.17.1 | Codegen runner |
| easy_localization | mandatory runtime | 3.0.8 | EN/BN localization (asset JSON, no generator needed) |
| flutter_localizations | supporting runtime (sdk) | sdk | GlobalWidgetsLocalizations delegate — required for bn locale support |
| cupertino_ui | supporting runtime | 1.1.8 | GlobalCupertinoLocalizations delegate (split from flutter SDK in 3.50) |
| shared_preferences | supporting runtime | 2.5.6 | Read-flag persistence |
| connectivity_plus | supporting runtime | 7.3.2 | Offline detection for mock |
| mocktail | supporting dev | 1.0.5 | Test doubles where justified |
| material_ui | mandatory runtime | 1.13.0 | **Required by Flutter 3.50.2** — `package:flutter/material.dart` is deprecated after v3.47.0-pre in favor of this package; scaffold and all UI code must import it |
| flutter_test / integration_test | SDK dev | sdk | Testing |
| cupertino_icons / flutter_lints | existing | 1.0.9 / 6.0.0 | Retained (icons + lint set) |

Notes:
- Codegen trio (riverpod_annotation 4.0.8 / riverpod_generator 4.0.10 /
  flutter_riverpod 3.5.0) resolved together by `pub add` — verified compatible.
- `intl` arrives transitively (easy_localization); add as direct dep in Phase 07/11
  only if `DateFormat` import requires it.
- Explicitly rejected: fpdart/either (in-house `Result` — YAGNI), hive/isar/drift,
  flutter_hooks, provider/get_it, retrofit, easy_localization generator.

Compatibility verified: `flutter pub get` clean; `flutter analyze` 0 issues;
scaffold `flutter test` passes.

Phase 05 additions (verified): `flutter_localizations` (sdk) + `cupertino_ui` 1.1.8 —
MaterialApp localization delegates for bn support. `material_ui` confirmed as the
real relocated Material library (full API: Scaffold/ThemeData/FilterChip/SnackBar/
Icons + GlobalMaterialLocalizations). Router uses a plain `Provider<GoRouter>` for
now; riverpod_annotation codegen arrives with feature providers (Phase 06/09).

## 4. Provider Graph (generated via riverpod_annotation — implemented Phase 09)

```text
sharedPreferencesProvider.future ──► readStateStoreProvider.future
        │                                   │
        │                    noticeBootstrapProvider.future
        │                    (dataset validate → store read → reconcile)
        │                                   │
        │              mockHttpAdapterProvider.future
        │              (authoritative mock runtime, keepAlive)
        │                        dioProvider.future
        │                                   │
        │                 noticesApiDataSourceProvider.future
        │                                   │
        │                noticeRepositoryProvider.future ◄── debugFlagsProvider
        │                                   │            (same MockDebugControls
        │              ┌────────────────────┼────────────┐   instance as adapter)
        │   getNoticesProvider.future  markNoticeReadProvider.future
        │   markAllNoticesReadProvider.future
        │                                   │
        └──────────────► noticesProvider (Notifier<NoticesUiState>, keepAlive)
                                   │
                    derived: visibleNoticesProvider, unreadCountProvider
```

- `noticesProvider`: `Notifier<NoticesUiState>` (generated name; class
  `NoticesNotifier`) — single owner of collection, filter, expansion, pending ops,
  and recoverable save failures. Filter and expanded ids live **inside** the
  immutable state (no separate notifier providers — avoids split-state sync bugs).
- Connectivity: the adapter's injectable isOnline probe calls
  Connectivity().checkConnectivity() directly per request (Phase 13 —
  a StreamProvider-backed probe was removed after device testing proved
  its .future never completed without an active listener, hanging every
  request). It is the mock's offline-simulation signal only — not proof of
  internet reachability.
- `debugFlagsProvider`: exposes the same `MockDebugControls` instance injected
  into the adapter (identity-verified in tests).
- Lifetimes: all composition providers `keepAlive` — the adapter/dataset/storage
  are never recreated on refresh, filter, locale, or theme changes; only a
  bootstrap retry (`retryLoad` with no repository) invalidates the chain.
- Async completions guarded by `_disposed` + fetch-epoch checks (§7).

## 5. Data Flows

**Fetch:** View → `noticesNotifier.refresh()` → `GetNotices` → repository →
dataSource → Dio → `MockHttpAdapter` (delay 5s, connectivity+debug checks) → DTO →
mapper → entity list → state `{ready, notices}`. Persistence read happens once at
bootstrap (hydration), not per fetch.

**Mark read (individual):** tap → expand id → guard pending → snapshot `{id: wasRead}` →
optimistic `is_read=true` → `MarkNoticeRead` → POST (500ms) → success: persist id via
`ReadStateStore`, commit → failure: restore snapshot for that id only → emit retryable
failure → view shows `AppSnackbar` with Retry → Retry re-invokes same notifier method
(pending guard still applies; one-shot debug flag already consumed).

**Mark all:** same shape with snapshot of all unread ids → POST read-all → persist all
→ failure restores exactly the snapshotted ids (see §7 conflict rule).

## 6. Mock API Architecture (summary — details in MOCK_API.md)

`MockHttpAdapter implements HttpClientAdapter` routes on `method + path`:

| Request | Behavior |
|---------|----------|
| `GET /notices` | optional `?filter=unread`; 5s delay; returns `{server_time, notices}` |
| `POST /notices/{id}/read` | 500ms; `{id, is_read:true}`; mutates in-memory flags |
| `POST /notices/{id}/read-all`* | — |
| `POST /notices/read-all` | 500ms; `{updated:n}`; mutates all flags |

*actual routes per brief: `POST /notices/{id}/read`, `POST /notices/read-all`.

In-memory authoritative read-flag map seeded at construction from persisted ids.
Debug flags (failNextLoad, failNextSave, emptyResponse) checked deterministically;
each consumed once. Offline: connectivity state → `DioException(connectionError)` →
mapped to `NetworkFailure`. DTOs validated via json_serializable; malformed payloads →
`ParseFailure`.

## 7. Concurrency & State Transition Strategy

State machine (noticesNotifier): `initial → loading → ready ⇄ refreshing`,
`ready → error(retryable)`, `error → loading` on Retry. Empty is a derived view state
(`ready` + empty filtered list), not a fetch status.

**Pending ops:** `pendingOps: Set<String>` keyed `read:<id>` / `bulk` inside
`NoticesUiState`. Every mutating method checks its key — duplicate calls return
immediately (double-tap/Retry protection, FR09). While `bulk` is pending, new
individual saves are refused (the bulk covers them); individual pending ops do
not block bulk — its execution-time snapshot simply excludes ids already
optimistically read.

**Serialized mutation queue (implemented simplification):** all saves run
through a single `_opQueue` future chain — at most one repository mutation is
in flight. This subsumes the originally sketched per-id `lastOpSeq` rollback
guards: snapshots can never overlap, so rollback is always safe and an
individual-vs-bulk conflict resolves by execution order (verified by test:
bulk failure cannot resurrect an id committed by an earlier individual save).
Trade-off: mutations are strictly ordered, matching the adapter's own
`_mutationQueue` — no throughput concern at 12 notices.

**Targeted rollback:** individual failure restores `is_read=false` **only** for
that id and only while the optimistic flag is still present (never clobbers a
newer committed value); bulk failure restores exactly the snapshot of ids that
were unread at call time. Expansion, filter, and unrelated successful ops are
preserved. Failures surface as `SaveFailureInfo.individual(id)` /
`.bulk()` — a typed retry context, not a raw exception; `consumeSaveFailure()`
is the one-time UI-effect acknowledgement and `retrySave()` re-validates
through the normal guards (safe no-op if state already moved on).

**Refresh during pending saves:** `_fetchInFlight` deduplicates overlapping
GETs; on success the fresh list is merged id-by-id — ids covered by pending
ops keep their local optimistic `is_read`, everything else takes server truth
- Phase 13 correctness: isOnline is an injectable probe calling
  Connectivity().checkConnectivity() per request; _mergeReadFlags was
  replaced by revision-aware _applyFetchedFlags + uncertain-commit
  reconciliation (_saveSeq/_fetchSaveSeq/_uncertainIds);
arrive after a newer fetch started (defensive; overlap is already prevented).
A refresh **failure** keeps existing data and surfaces `loadFailure` on the
ready state; an initial failure yields `status=error` + typed `Failure`.

**Unread-filter expansion rule (REVISED, Phase 04 approved):** opening an unread
notice under the Unread filter expands it in place and optimistically marks it read
(badge decrements immediately), but the expanded card is **temporarily retained** in
the Unread list so its full body stays readable. The read notice leaves the Unread
list when the card is collapsed or when the user switches filters. On save failure the
unread state and count are restored and content stays readable. Implementation: a
derived-visibility set (`temporarilyVisibleIds`) overlaid on the filtered collection —
authoritative read state is never duplicated; the overlay clears on collapse/filter
change. Caught-up state = Unread filter with zero unread **and** no temporarily
visible cards.

**Ordering:** asset order preserved (published_at is time-only — no reliable sort key;
see MOCK_API.md). Stable identity via `id` keys.

**Category filter (BF01, post-core):** `NoticeFilter` is a sealed type
`All | Unread | Category(cat)` — single-select chips; category chips generated from
categories present in the dataset. Designed now, implemented in Phase 12.

## 8. Persistence Architecture (details in LOCAL_STORAGE.md)

SharedPreferences, single key `notice_101.read_ids.v1` → JSON array of read ids.
Hydrated once at bootstrap → seeds mock adapter memory (single source of truth remains
the adapter; prefs is its durable mirror). Writes occur **only after successful POST** —
failed ops never persist. Obsolete ids ignored on read. Storage failures → `StorageFailure`
→ surfaced, never silent; session state unaffected.

## 9. UI & Design System Architecture

**Mandatory constraint (Phase 10.1, owner-established): strict stateless UI.**
Every project-owned widget is a `StatelessWidget` or `ConsumerWidget`. Prohibited
in `lib/`: `StatefulWidget`, `ConsumerStatefulWidget`, `State`/`ConsumerState`
subclasses, `StatefulBuilder`, hook widgets, `setState`, widget-local mutable
state, widget-owned lifecycle/controller/subscription management. This
supersedes all earlier lifecycle-based exceptions. Riverpod (providers,
notifiers, `ref.listen`/`ref.watch`) is the sole application/presentation
state mechanism; Flutter SDK and third-party internals are exempt.
Enforcement: `test/architecture/stateless_ui_compliance_test.dart` scans all
project-owned `lib/**/*.dart` (excluding generated files) for prohibited
patterns after stripping comments/strings — regex-based guard combined with
manual review, not a completeness proof.

- Theme: `ThemeData` light/dark built from `app_colors.dart` tokens (official palette
  #0891B2/#E6F6FA/#0F2530/#E5484D); `ColorScheme` + `TextTheme`; spacing/radii/icon
  tokens in `app_spacing.dart`; optional `ThemeExtension` only if a token group needs it.
- Components: global widgets (`core/widgets`) for truly reusable primitives; feature
  widgets under `features/notices/presentation/widgets`; screen-only pieces under
  `views/notices/widgets`. No speculative wrappers.
- Responsive: `ResponsiveContainer` caps content width (~680 logical px) centered;
  breakpoints for phones/tablets; SafeArea + textScaler respected.
- Demo mechanism: `DebugMockControlsButton` (`features/notices/presentation/
  widgets/debug_mock_controls.dart`) — `kDebugMode`-gated icon button opening a
  bottom sheet bound to the shared `MockDebugControls` instance; shrinks to
  nothing in release. No extra screens/routes.

## 10. Testing Architecture

`test/` mirrors `lib/`. Doubles: fake `NoticeApiDataSource`/repository for notifier and
widget tests; `SharedPreferences.setMockInitialValues` for storage; fake connectivity
stream; mocktail for Dio adapter edge cases where justified.

- **Unit:** Result/Failure mapping, DTO↔entity mapper, repository merge/persist logic,
  adapter routing/delays/one-shot failures, store schema/obsolete ids, notifier
  transitions incl. rollback/concurrency/refresh-merge.
- **Widget:** all 7 visual states, chips+badge, expansion, snackbar retry, EN/BN,
  light/dark, small-screen/text-scale, semantics labels.
- **Architecture compliance:** `test/architecture/stateless_ui_compliance_test.dart`
  enforces the Phase 10.1 strict-stateless rule on all project-owned `lib/` code.
- **Integration (`integration_test/`):** real 5s skeleton, refresh, expand+read,
  bulk read, forced failures+retry, offline→reconnect, process restart persistence.
- Deterministic timing via injected `delay` parameters/fake clocks where possible;
  device restart verification documented separately from simulated tests.
- Coverage: `flutter test --coverage`; target ≥95% meaningful non-generated LOC.

## 11. Phase 04–09 Outcome (implemented so far)

Phase 06 — domain layer implemented (pure Dart, no Flutter/Riverpod/Dio imports):
- `domain/entities/notice.dart` — hand-written immutable entity (const ctor, full
  `==`/`hashCode`, `copyWith(isRead)`); freezed deliberately NOT used for the entity
  to avoid codegen in the domain phase; DTOs will use freezed in Phase 07.
- `domain/entities/notice_category.dart` — enum {classes, exams, general} + stable id.
- `domain/repositories/notice_repository.dart` — contract: `fetchNotices({unreadOnly})`,
  `markNoticeRead(id)` (idempotent), `markAllNoticesRead()` → `Result<T>`.
- `domain/usecases/` — GetNotices, MarkNoticeRead (validates non-empty id →
  ValidationFailure), MarkAllNoticesRead. Thin pass-throughs justified: single
  business-rule location per operation, constructor injection, no base-class ceremony.
- `core/errors/failures.dart` — added `ValidationFailure` (domain input validation).
- `publishedAt` stored raw `HH:mm:ss`; display formatting deferred to presentation.

Phase 07 — data layer implemented:
- `data/models/notice_dto.dart` + `api_responses.dart` — freezed 4.x DTOs with
  generated `.freezed.dart`/`.g.dart`; exact wire field names via `@JsonKey`.
- `data/datasources/notices_dataset.dart` — parses `assets/data/notices.json`
  (12 records); `load()` uses rootBundle, `parse()` is pure for tests.
- `data/datasources/mock_http_adapter.dart` — Dio `HttpClientAdapter`; routes
  GET /notices(+?filter=unread), POST /notices/{id}/read, POST /notices/read-all;
  injected getDelay(5s)/postDelay(500ms), clock, `isOnline` probe, debug
  controls; authoritative in-memory `_readIds` (dataset `is_read` ∪
  `initialReadIds`); `noticeById` exposes current state without extra GET.
- `data/datasources/notices_api_data_source.dart` — typed Dio calls → DTOs.
- `data/datasources/mock_debug_controls.dart` — failNextLoad/failNextSave
  (one-shot 500s) + emptyResponse toggle.
- `data/mappers/notice_mapper.dart` — DTO→entity; validates id/category/
  HH:mm:ss/non-empty bilingual fields; duplicate-id detection; throws
  FormatException → repository maps to ParseFailure.
- `data/repositories/notice_repository_impl.dart` — implements domain contract;
  maps DioException→Network/ServerFailure, FormatException/TypeError→ParseFailure;
  markNoticeRead resolves entity via adapter.noticeById (no extra GET).
- Read flags are IN-MEMORY ONLY in Phase 07 (do not survive restart); the
  `initialReadIds` ctor seam is the Phase 08 hydration boundary.

Phase 08 — persistence implemented:
- `core/storage/read_state_store.dart` — `ReadStateStore` contract +
  `SharedPreferencesReadStateStore` (key `notice_101.read_ids.v1`, JSON
  `{"read_ids":[sorted]}`); corrupt payloads → ParseFailure, I/O → StorageFailure.
- `MockHttpAdapter` gained `store` param + `_mutationQueue` serialization +
  persist-before-publish commit boundary; storage failure → 500
  `storage_failure` → `StorageFailure` in repository.
- `data/notice_runtime.dart` — `loadNoticeBootstrap()` hydration: dataset
  validate → store read → obsolete-id reconcile → `NoticeBootstrap.readIds`
  for `initialReadIds`. Phase 09 composition seam.
- Dataset corrected per owner-supplied authoritative Bangla (n_001–n_005).

Phase 09 — presentation state management implemented:
- `presentation/states/notice_filter.dart` — sealed `NoticeFilter {All, Unread}`
  (Category slot reserved for Phase 12 per approved design).
- `presentation/states/notices_state.dart` — immutable `NoticesUiState`
  (hand-written value type matching the domain-entity convention): status
  machine `loading/refreshing/ready/error`, `hasLoaded`, notices, filter,
  expandedIds, temporarilyVisibleIds, pendingOps, `loadFailure`,
  `SaveFailureInfo` retry context; derived getters `unreadCount`,
  `visibleNotices`, `isDatasetEmpty`, `isCaughtUp`, `canMarkAllRead`.
- `presentation/viewmodels/notices_notifier.dart` — `NoticesNotifier`
  (`@Riverpod(keepAlive: true)` → `noticesProvider`): async `build()` waits on
  `noticeRepositoryProvider` (which transitively awaits hydration), initial
  fetch, refresh, filter/expand, optimistic individual + bulk saves with
  targeted rollback, serialized `_opQueue`, pending-op guards, retry context;
  derived `visibleNoticesProvider`/`unreadCountProvider`.
- `app/providers/app_providers.dart` — full generated DI graph (see §4);
  `app/providers/debug_flags_provider.dart` — shared controls instance.
- `data/notice_runtime.dart` consumed via `noticeBootstrapProvider` —
  hydration completes before the adapter/repository/first fetch exist.

Phase 10 — Notices UI implemented (BootstrapView removed):
- `presentation/views/notices_view.dart` — `NoticesView`
  (`ConsumerStatefulWidget`; `listenManual` drains the one-time
  `saveFailures` effect queue and dedupes refresh-error snackbars). Single
  `/` GoRoute target; renders all wireframe states from `noticesProvider`.
- `presentation/widgets/` — `NoticeFilterBar` (All/Unread chips + reactive
  badge), `NoticeList` (lazy, id-keyed), `NoticeCard` (category icon,
  localized title/metadata, New indicator, read/unread treatment,
  in-place expansion), `NoticeCategoryIcon`, `NoticeExpandedContent`,
  `NoticeListSkeleton` (5 `AppSkeleton` rows), `DebugMockControlsButton` +
  `_DebugControlsSheet` (kDebugMode-gated).
- Core widgets reused: `AppEmptyState` (empty + caught-up), `AppErrorState`
  + `AppButton` (error + Retry), `AppSnackbar` (dark snackbar + Retry
  action), `ResponsiveContainer`, `AppSkeleton`.
- Phase 09 correctness fixes: adapter `isOnline` is now `FutureOr<bool>`
  (initial connectivity awaited before first GET — offline-start race
  closed); stale GETs cannot clear committed flags — Phase 13
  replaced _mergeReadFlags OR-merge with revision-aware
  _applyFetchedFlags + _reconcileAfterSaveFailure() for
  uncertain commits; saveFailures FIFO keeps per-op contexts.
  layer so presentation reaches the same instance without importing
  data-layer files.
- Time display: `MaterialLocalizations.formatTimeOfDay` on parsed HH:mm:ss
  (locale-aware; no intl direct dependency). Category chips remain
  deferred to Phase 12.

Phase 10.1 — strict stateless refactoring (owner mandate):
- `NoticesView` → `ConsumerWidget`; `listenManual` + widget-owned effect
  drain replaced by declarative `ref.listen(noticesProvider, …)` in `build`.
  Save failures: entries not present in the previous state are presented
  once each (identity diff), then consumed; ScaffoldMessenger serializes
  snackbars FIFO. Load/refresh failures: presented once per failure
  instance via `identical` comparison — no widget-local bookkeeping.
- `_DebugControlsSheet` → `ConsumerWidget`; flag mutations go through
  `MockDebugControls` + `debugControlsRevisionProvider` (new generated
  `Notifier<int>`) so indicators rebuild without `setState`.
- `AppSkeleton` → `StatelessWidget`; shimmer `AnimationController` removed
  in favor of a static `skeletonBase` placeholder (assessment requires
  placeholders, not animation; reduced-motion trivially satisfied).
- Zero remaining prohibited patterns in `lib/` (verified by grep +
  compliance test).

Phase 05 — foundation implemented: bootstrap, router, themes, tokens, widgets (see
TECHNICAL_DECISIONS.md). Phase 04 — deps/FVM/branch (see §3a).

1. **Dependency versions** — resolved via `flutter pub add`; see §3a matrix.
2. **Unread-filter expansion** — REVISED per Phase 04 approval: expanded read notice is
   temporarily retained in the Unread list until collapsed/filtered away (§7).
3. **Asset-order listing** — retained (no sort; time-only timestamps).
4. **Phase 04 queued actions** — completed: `.fvmrc` pinned to 3.50.2; `material_ui`
   retained (discovered REQUIRED — see §3a note); branch renamed to `main`;
   Windows-native commands used throughout.

Phase 11 — localization, theme preference & accessibility refinement:
- `appThemeModeProvider` (generated, `Notifier<ThemeMode>`, keepAlive,
  session-scoped) is the single source of truth for light/dark/system;
  `MaterialApp.router.themeMode` watches it — theme changes rebuild the
  theme only, never the notice runtime or repository.
- `AppPreferencesMenu` (ConsumerWidget, PopupMenuButton) lives inside the
  filter bar's `Wrap` — language via `context.setLocale` (EN/BN) and
  theme via the provider. Header actions (Mark all read, debug controls)
  moved into the same `Wrap` so narrow screens and large text reflow
  instead of overflowing (fixes a measured 6.3px RenderFlex overflow at
  360px width / 1.5x text scale).
- Accessibility: composed card semantics (`title. time, category.
  status`) with `ExcludeSemantics` on the visual header; `AppFilterChip`
  gained an optional composed `semanticLabel` (Unread announces
  "Unread, N unread notices" as button+selected); `AppBadge` gained
  `semanticLabel`; skeleton exposes a loading label; WCAG-AA-verified
  tokens (`primaryStrong`, per-theme `accentText`) enforced by contrast
  unit tests in both themes.
- i18n: `prefs.*` + `notices.semantics.*` keys added to en.json/bn.json;
  unused `common.close` removed; key sets verified synchronized by test.


Phase 12 — approved bonus features (BF01/BF02/BF03):
- BF01 category dimension: `NoticesUiState.selectedCategory`
  (NoticeCategory?; null = all) is independent of the read-status
  `NoticeFilter`. `visibleNotices` applies read-filter (incl. temporary
  Unread retention) then category; `hasCategoryNotices` drives the
  category-empty state. `NoticeFilterBar` gained a second reflow-safe
  `Wrap` row of category chips; unread count and Mark all read stay
  global. No additional GET requests — purely derived state.
- BF02 bidirectional read/unread: `NoticeRepository.markNoticeUnread` +
  `MarkNoticeUnread` usecase mirror the read path; the mock adapter
  gained the bonus `POST /notices/{id}/unread` endpoint (same
  serialization, persist-before-publish, one-shot failure, delay, and
  404/validation rules). Pending-op keys generalized to `op:<id>`.
  `SaveFailureInfo.targetIsRead` preserves retry direction.
- Undo: `toggleReadStatus` returns an `UndoInfo` token (restoreIsRead +
  expectedCurrent) queued in `state.undoTokens` (FIFO, consumed via
  `consumeUndoToken`, same pattern as saveFailures). `undoReadToggle`
  re-enters the canonical mutation pipeline and no-ops when the current
  flag != expectedCurrent (stale-action protection) or an op is pending.
- Revision-aware GET merge replaced the OR-merge: local flags win for
  pending ids and when a save completed after the GET was issued
  (`_saveSeq` vs `_fetchSaveSeq`); ids in `_uncertainIds` (failed ops
  with unknown commit outcome) take fresh server truth so lost-response
  commits reconcile in BOTH directions.
- BF03 attachments: optional `NoticeAttachment{name,type}` on the entity;
  DTO keeps the raw `attachment` object and the mapper owns all
  validation (absent/malformed => null, never a parse failure). Rendered
  by `NoticeAttachmentChip` inside expanded content — display-only.
- UI: cards wrapped in horizontal `Dismissible` (`confirmDismiss`
  always false — never dismisses) for swipe toggle; expanded content
  gained an IconButton mark read/unread (accessible alternative) and the
  attachment chip. AppSnackbar gained a generic action slot for Undo;
  AppEmptyState gained an optional action slot for filter resets.
