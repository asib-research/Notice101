# Quality Audit — Phase 14

Scope: project-owned application code only (`lib/`, `test/`, `integration_test/`,
build configuration, docs accuracy). Date basis: post-Phase 13 state
(204 tests, 0 analyzer issues, 0 stateful violations).

## 1. Architecture & Code Quality

| Check | Result | Evidence |
|-------|--------|----------|
| All UI widgets Stateless/Consumer | PASS | Compliance test green; manual scan found only a comment mention of `AnimationController` in `app_skeleton.dart` (static placeholder by design). |
| Domain framework-independent | PASS | `features/notices/domain/**` imports only `core/errors` + entities; no Flutter/Dio imports. |
| Presentation ↛ data imports | PASS | Scripted import scan: zero `features/*/presentation` files import `features/*/data`. |
| Provider boundaries/lifecycle | PASS | Composition providers `keepAlive`; notifier guards `_disposed`/`_fetchInFlight`/`_fetchEpoch`; `ref.onDispose` wired. |
| Duplicate state/components | PASS | Single `noticesProvider` owns collection+filter+expansion; derived getters (`visibleNotices`, `unreadCount`, `hasCategoryNotices`) — no duplicated stores. |
| Dead code / TODO / suppressions | PASS | No TODO/FIXME/HACK; `dart analyze` reports zero issues incl. unused imports; no `// ignore:` suppressions in `lib/`. |
| Redundant dependencies | PASS | All 10 runtime deps have real imports (`material_ui` replaces `material.dart`; `cupertino_ui` supplies `GlobalCupertinoLocalizations`; `go_router` single route; `connectivity_plus` offline probe). |
| Naming/folder consistency | PASS | Feature-first layout, typed `Failure` hierarchy, reusable `core/widgets`. |

**Findings:** none requiring fixes. No cosmetic refactoring performed.

## 2. Performance Audit (source-level; no profiler run)

| Area | Observation | Verdict |
|------|-------------|---------|
| Provider subscriptions | `NoticesView` uses one `ref.watch(noticesProvider)` + `ref.listen` for effects; `ref.read(notifier)` for callbacks. Whole-state rebuild per emission is acceptable at 12 items; selective `.select` would be premature. | OK |
| List rendering | `ListView.separated` lazy builder, stable `ValueKey(notice.id)` on cards and `swipe_<id>` on Dismissibles. | OK |
| Derivations | `visibleNotices`/`unreadCount` are O(n) getters over ≤12 items, recomputed per build — trivial cost. | OK |
| Dataset init | JSON parsed once at bootstrap (`noticeBootstrapProvider`, keepAlive); mapper validates all 12 records up front. | OK |
| Storage writes | Persist-before-publish only on committed mutations; no writes on read/expand/locale/theme. | OK |
| Mutation serialization | Single `_opQueue`; pending-op set blocks duplicates; stale-response epoch guards. | OK |
| Snackbar/Undo queues | FIFO lists consumed once via identity-diff in `ref.listen`; bounded by user gesture rate; no leak (state-scoped). | OK |
| Disposal/lifecycle | `_disposed` flag + `ref.onDispose`; async completions check before `state=`. | OK |
| Theme/locale switching | `appThemeModeProvider`/`context.setLocale` — providers and repository are keepAlive; no recreation or refetch (widget-tested). | OK |
| Intentional delays | 5s GET / 500ms POST preserved per spec. | OK |

**Measured result (from Phase 13 device run, not re-measured):** cold load to
populated list ≈ 8s wall including hydration + the intentional 5s mock GET on
a TECNO KF8 (low-end Android 11). No FPS/memory profiling was performed —
`flutter run --profile`/DevTools timeline was judged disproportionate for a
12-item single-screen mock app; no caching/isolate/memoization layers added
(per mandate: no optimization without demonstrated need).

## 3. Security & Reliability

- **Secrets/credentials:** none in repo — scanned `lib/`, `assets/`, configs;
  only fictional data. No API keys (mock-only app).
- **Permissions:** `AndroidManifest.xml` declares zero permissions — correct
  for a mock app with no real network. iOS `Info.plist` has no custom usage
  descriptions. `connectivity_plus`/`shared_preferences` need none beyond
  plugin-merged defaults.
- **External requests:** none — all data from bundled `assets/data/
  notices.json`; attachment `url` fields are validated `https` metadata
  rendered display-only (no launch/download/viewer).
- **Input validation:** DTO→mapper validates all fields; malformed
  attachments degrade to `null`; invalid ids → `ValidationFailure`/404-typed
  failures; corrupt JSON → `ParseFailure` at bootstrap.
- **Storage:** corrupt payload → fallback to dataset defaults (tested);
  missing vs stored-empty distinguished; obsolete ids ignored; failed writes
  never persisted (persist-before-publish boundary tested).
- **Concurrency:** revision-aware Undo (ABA-safe), uncertain-commit
  reconciliation both directions, serialized ops, stale GET protection —
  all regression-tested.
- **Dependency advisories:** `fvm flutter pub outdated` run — all deps
  current within constraints; only `cupertino_icons` 1.0.9→2.0.0 is a major
  bump (not applied — would need pubspec change, not authorized) and
  transitive patch/minor updates available (not applied — no upgrades
  without authorization). Flutter/Dart has no built-in advisory DB command;
  `pub outdated` + pinned `pubspec.lock` is the available tooling. No known
  critical advisories observed for the pinned set.
- **Logging:** no sensitive logging; debug controls are debug-build-gated.

**Not claimed:** encrypted storage (plain SharedPreferences by design),
crash-proof persistence, or internet reachability (`checkConnectivity()`
reports interface availability only — documented in MOCK_API/ARCHITECTURE).

## 4. Build Configuration — `kotlin.incremental=false`

**Decision: RETAIN.** Evidence: without it, every Android build on this
machine failed with `Could not close incremental caches … caches-jvm`
(class-fq-name-to-source.tab corruption); `flutter clean` and Gradle daemon
kills did not resolve it. The flag is a standard, machine-agnostic Gradle
workaround (disables Kotlin incremental compilation caches only — slightly
slower rebuilds, zero functional/security impact, reproducible on any
machine). Removing it would reintroduce a build blocker; keeping it is
harmless if the corruption was machine-specific. Documented limitation:
incremental Kotlin compilation caching is disabled project-wide.

Flutter SDK pin (FVM), `pubspec.lock`, and generated files (`*.g.dart`,
`*.freezed.dart`) preserved; no upgrades made.

## 5. Requirements Verification Accuracy

REQUIREMENTS.md statuses corrected in Phase 14:

- FR10 now reads "in-process restart e2e; literal cold-process kill/relaunch
  pending manual check" — in-process provider recreation is NOT described
  as a cold restart.
- FR03 notes the on-device pull gesture was flaky; the `notifier.refresh()`
  path was verified on device while the gesture itself remains
  widget-tested.
- FR13 notes the offline path is covered by adapter/notifier/widget tests;
  a live radio-off device check remains manual.
- BF01–03 notes swipe feel + screen-reader alternative pending Phase 16.
- TESTING.md §7 already enumerates all manual items (cold restart,
  airplane-mode offline, TalkBack, wireframe fidelity, screenshots,
  recording, theme-on-device). `checkConnectivity` documented as
  interface-availability, not reachability.

## 6. Coverage Improvement

Phase 13 baseline: raw 93.1% (1322/1420), non-generated 94.8% (1161/1225).

Phase 14 added 5 focused tests (no production changes, no padding):

- `app_theme_test.dart`: `AppThemeExtension.copyWith` override/preserve
  (covers the 9-line `copyWith` body).
- `notice_domain_test.dart`: `NoticeAttachment` equality/hashCode,
  `Result.valueOrNull`/`failureOrNull` both variants, `Failure.isRetryable`
  truth table.
- `phase12_bonus_test.dart`: `NoticesUiState` derived getters
  (`saveFailureQueue`, `saveFailure`, `undoToken`, `unreadCount`,
  `hasCategoryNotices`, empty-state nulls).

Result: **209 tests, all passing**; raw 94.2% (1336/1419), non-generated
**96.0%** (1175/1224) — the 95% internal target is met. Remaining
uncovered lines are genuinely hard-to-reach defensive branches
(device-only `isOnline` internals exercised on device, `toString`s,
rare error mappings) — documented, not padded.
defensive branches (device-only `isOnline` internals exercised on device,
`toString`s, rare error mappings) — documented, not padded.

## 7. Final Quality Gate

- FR01–FR19 + BF01–BF03 implemented (REQUIREMENTS.md matrix).
- Exactly 12 bilingual notices; original five starter records preserved
  (dataset validation test).
- Single application route (`app_router.dart`).
- Complete EN/BN localization (sync test enforces key parity).
- Light/dark/system themes via `appThemeModeProvider`.
- Responsive + accessible UI (contrast tests, semantics, 360px/1.5× text).
- No unnecessary runtime recreation/refetches (keepAlive graph,
  widget-tested locale/theme preservation).
- Zero stateful violations; zero boundary violations; no unauthorized
  features/routes/dependencies.

## 8. Remaining Risks

- RESOLVED Phase 16: cold-process restart (force-stop verified both
  directions), radio-off offline→Retry, physical pull-to-refresh, TalkBack
  activation path, tablet portrait/landscape (tablet_api36 emulator),
  screenshots (14) + ~49s demo recording captured.
- Still manual: TalkBack speech quality, swipe feel judgment, wireframe
  visual fidelity (human review of docs/screenshots/ pending).
- Coverage is line coverage — does not prove branch coverage.
