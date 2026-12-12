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
`debugFlagsProvider` (debug builds), connectivity stream. Everything else resolves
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
│   │   └── connectivity_provider.dart # StreamProvider<bool> online status (connectivity_plus)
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

## 4. Provider Graph (generated via riverpod_annotation)

```text
sharedPreferencesProvider ──► readStateStoreProvider ──► initialReadIdsProvider
                                                        │
connectivityStreamProvider ──► mockHttpAdapterProvider ─┤
debugFlagsProvider ─────────────────────────────────────┤
                                                        ▼
                                              dioProvider (baseOptions)
                                                        │
                                              noticesApiDataSourceProvider
                                                        │
                                              noticeRepositoryProvider
                                              ┌─────────┴──────────┐
                                   getNoticesProvider  markNoticeReadProvider
                                   markAllNoticesReadProvider
                                                        │
                              noticesNotifierProvider (authoritative state)
                                   │            │            │
                    activeFilterProvider  expandedIdsProvider  derived:
                    visibleNoticesProvider, unreadCountProvider
                                                        │
                                              appRouterProvider → NoticesView
```

- `noticesNotifierProvider`: `Notifier<NoticesUiState>` — holds `AsyncValue`-style
  `{status, notices, pendingOps, lastError}`; owns fetch/refresh/markRead/markAllRead.
- `activeFilterProvider`: `Notifier<NoticeFilter>`; `expandedIdsProvider`:
  `Notifier<Set<String>>`; `visibleNoticesProvider`/`unreadCountProvider`: derived
  `Provider`s — no duplicated mutable counters (FR02/SSOT).
- Lifecycles: app-scoped providers (`keepAlive` default for singletons); screen providers
  auto-dispose where ephemeral. Async completions guarded by mounted/disposal checks.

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

**Pending ops:** `pendingOps: Map<String, PendingOp>` keyed `read:<id>` / `bulk`.
Every mutating method first checks its key — duplicate calls return immediately
(double-tap/Retry protection, FR09).

**Snapshots & rollback:** each `PendingOp` stores `{affectedIds → previousIsRead}`.
On failure, restore `is_read` for affected ids **only where** `current.is_read ==
optimisticTarget` AND the id has no newer committed op — tracked by a per-notice
`lastOpSeq` (monotonic). This guarantees bulk rollback cannot resurrect a notice that a
concurrent individual save already committed, and individual rollback cannot overwrite
unrelated successes (FR07).

**Refresh during pending saves:** GET response merged id-by-id: ids with pending ops
keep their optimistic local value; all others take server truth. Request epoch counter
discards stale GET responses.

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

- Theme: `ThemeData` light/dark built from `app_colors.dart` tokens (official palette
  #0891B2/#E6F6FA/#0F2530/#E5484D); `ColorScheme` + `TextTheme`; spacing/radii/icon
  tokens in `app_spacing.dart`; optional `ThemeExtension` only if a token group needs it.
- Components: global widgets (`core/widgets`) for truly reusable primitives; feature
  widgets under `features/notices/presentation/widgets`; screen-only pieces under
  `views/notices/widgets`. No speculative wrappers.
- Responsive: `ResponsiveContainer` caps content width (~680 logical px) centered;
  breakpoints for phones/tablets; SafeArea + textScaler respected.
- Demo mechanism: `debug_flags_panel.dart` — a small, debug-build-only overflow/menu
  entry (documented in README), plus locale/theme toggles in the same unobtrusive panel.
  No extra screens/routes.

## 10. Testing Architecture

`test/` mirrors `lib/`. Doubles: fake `NoticeApiDataSource`/repository for notifier and
widget tests; `SharedPreferences.setMockInitialValues` for storage; fake connectivity
stream; mocktail for Dio adapter edge cases where justified.

- **Unit:** Result/Failure mapping, DTO↔entity mapper, repository merge/persist logic,
  adapter routing/delays/one-shot failures, store schema/obsolete ids, notifier
  transitions incl. rollback/concurrency/refresh-merge.
- **Widget:** all 7 visual states, chips+badge, expansion, snackbar retry, EN/BN,
  light/dark, small-screen/text-scale, semantics labels.
- **Integration (`integration_test/`):** real 5s skeleton, refresh, expand+read,
  bulk read, forced failures+retry, offline→reconnect, process restart persistence.
- Deterministic timing via injected `delay` parameters/fake clocks where possible;
  device restart verification documented separately from simulated tests.
- Coverage: `flutter test --coverage`; target ≥95% meaningful non-generated LOC.

## 11. Phase 04/05/06 Outcome (implemented so far)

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

Phase 05 — foundation implemented: bootstrap, router, themes, tokens, widgets (see
TECHNICAL_DECISIONS.md). Phase 04 — deps/FVM/branch (see §3a).

1. **Dependency versions** — resolved via `flutter pub add`; see §3a matrix.
2. **Unread-filter expansion** — REVISED per Phase 04 approval: expanded read notice is
   temporarily retained in the Unread list until collapsed/filtered away (§7).
3. **Asset-order listing** — retained (no sort; time-only timestamps).
4. **Phase 04 queued actions** — completed: `.fvmrc` pinned to 3.50.2; `material_ui`
   retained (discovered REQUIRED — see §3a note); branch renamed to `main`;
   Windows-native commands used throughout.
