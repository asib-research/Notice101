# Testing Strategy & Results (Phase 13)

## 1. Test Pyramid

| Layer | Location | Runner | Covers |
|-------|----------|--------|--------|
| Unit | `test/**` | `fvm flutter test` | Domain entities/usecases, DTO/mapper validation, mock adapter contracts (all endpoints, delays, one-shot failures, idempotency, persistence commit boundary), SharedPreferences store (missing/empty/corrupt/obsolete), notifier state machine (filters, optimistic ops, rollback, concurrency, undo, reconciliation). |
| Widget | `test/**` | `fvm flutter test` | All UI states (loading skeleton, populated, expanded, empty variants, error, caught-up), chips/snackbar/semantics, swipe + accessible alternative, attachment chip, EN/BN rendering, theme switching, responsive layouts, large text, strict-stateless compliance. |
| Provider/integration-unit | `test/app` | `fvm flutter test` | Real composition root with asset-primed overrides (`app_test.dart`). |
| Device integration | `integration_test/**` | `fvm flutter test integration_test/<file> -d <device>` | REAL composition untouched: real SharedPreferences, real connectivity_plus, real bundled assets, real 5s GET delay, real debug controls sheet. |

## 2. Commands (Windows / FVM)

```powershell
fvm flutter analyze
fvm flutter test                 # unit + widget suite
fvm flutter test --coverage      # writes coverage/lcov.info
fvm flutter test integration_test/notices_e2e_test.dart -d 066622515I101039
fvm flutter test integration_test/restart_persistence_test.dart -d 066622515I101039
fvm flutter test integration_test/connectivity_subscription_test.dart -d 066622515I101039
```

## 3. Coverage Methodology

- Tool: `flutter test --coverage` → `coverage/lcov.info` (line coverage only —
  it does NOT prove branch coverage or correctness).
- Exclusions for the "non-generated" figure: `*.g.dart`, `*.freezed.dart`,
  `*.gr.dart` (build_runner output — never hand-edited, excluded from the
  quality target). No source exclusions, no weakened tests.
- Phase 13 result: **204 tests, all passing**; raw line coverage **93.1%**
  (1322/1420); non-generated application line coverage **94.8%** (1161/1225).
- Remaining uncovered lines are concentrated in: the `isOnline` probe
  (device-only path, verified on TECNO KF8), debug-controls widget branches,
  trivial `toString`/copyWith/error-message branches, and a few dark-theme
  token lines. The 95% internal target is effectively met; the residual is
  documented rather than padded with meaningless tests.

## 4. Confirmed Defects Found by Phase 13 & Fixes

| # | Defect | Severity | Fix | Regression coverage |
|---|--------|----------|-----|---------------------|
| 1 | **Infinite skeleton on real device** — `isOnline` awaited `connectivityProvider.future`, but nothing kept the `StreamProvider` subscribed (no listeners anywhere); `.future` never completed, so every mock request hung before the 5s delay. Invisible to widget tests (they inject `isOnline: () => true`). | Critical | `isOnline` now calls `Connectivity().checkConnectivity()` directly per request (fresher truth, no subscription semantics). `core/network/connectivity_provider.dart(.g.dart)` deleted — it had no other consumer. | `integration_test/connectivity_subscription_test.dart` (real GET through full provider chain on device); e2e suite. |
| 2 | **Undo ABA** — read→unread→read could revalidate an obsolete Undo token when `expectedCurrent` coincidentally matched again. | High | `UndoInfo.revision` + per-notice `_revisions` map bumped on every mutation path (individual, bulk-affected, undo, retry); `undoReadToggle` rejects on revision mismatch. | `phase12_bonus_test.dart` ABA regression tests. |
| 3 | **Persisted-seed gap** — adapter seeded `_readIds` as `dataset.is_read ∪ persisted`, resurrecting explicitly-unread notices on restart; missing-vs-empty storage indistinguishable. | High | `persistedReadIds` is authoritative when non-null; `readReadIds` returns `Success(null)` for missing key vs `Success({})` for stored-empty; `NoticeBootstrap.readIds` is `Set<String>?`. | `bidirectional_persistence_test.dart` (authoritative-seed, persisted-empty-set). |
| 4 | **Uncertain-commit merge order** — a failed op's id could keep stale local intent over fresher server truth when racing newer commits. | Medium | Uncertain reconcile simplified: fresh server truth is the default for uncertain ids; `_uncertainIds` cleared via fetch snapshot. | `notices_notifier_test.dart` raced-uncertain cases. |
| 5 | **Attachment URL unvalidated** — BF03 required validated optional link metadata; only name/type existed. | Medium | Wire schema extended to `{name,type,url}`; `_attachmentTypes` allowlist + URL validation in `notice_mapper.dart`; malformed ⇒ `attachment: null` (chip hidden); 4/12 records carry fictional attachments. Display-only preserved. | `notice_attachment_test.dart` URL-validation cases. |
| 6 | Kotlin incremental-cache corruption (`Could not close incremental caches … class-fq-name-to-source.tab`) blocked ALL Android builds on this machine — `flutter clean` and daemon kills did not help. | Build | `kotlin.incremental=false` added to `android/gradle.properties` (documented build fix, not a security/compliance control). | n/a (build infra). |

## 5. Device Verification — TECNO KF8 (Android 11, API 30, WiFi+LTE)

`fvm flutter devices` confirmed the device; no emulator was assumed.

**`notices_e2e_test.dart` — PASS** (real composition, ~77s):
- Skeleton visible during the real initial GET; load completed (≈8s wall
  incl. hydration + real 5s mock delay).
- Lazy-list scroll verified both directions (all 12 records reachable).
- Pull-to-refresh → reload (see harness note below).
- Mark all read → swipe 'Holiday notice' → 'Marked as unread' + Undo →
  restored read (verified via expanded-card 'Mark as unread' action).
- Category filter (Exams) + reset (All categories).
- Expand → localized body; 'Exam reminder' → `model_test_schedule.pdf`
  attachment chip rendered.
- Debug sheet → 'Fail next save once' → swipe 'App update available' →
  deterministic failure → rollback → 'Couldn't mark the notice as
  unread' + Retry → 'New' badge reappeared (unread restored).
- Empty-response mode → refresh → 'No notices yet' → Restore normal →
  refresh → dataset back.
- Mark all read → Unread filter → "You're all caught up".
- Preferences menu → বাংলা → 'নোটিসসমূহ' → English → 'Notices'.

**`restart_persistence_test.dart` — PASS (2 tests)**:
- seed: real `markAllRead` → persist-before-publish → disk contains ids.
- restart: brand-new `ProviderContainer` + widget tree (full provider/
  runtime recreation) → hydration seeds read state → n_001 shows no
  'New' badge; disk payload verified.

**`connectivity_subscription_test.dart` — PASS**: full provider chain +
real `fetchNotices()` returns 12 notices on device (defect #1 regression).

### Harness limitations discovered (documented, not hidden)

- **`flutter test integration_test/` wipes app data on every invocation**
  (verified with a write/read marker probe across two runs). Cross-process
  persistence therefore cannot span two `flutter test` runs; the restart
  suite uses seed+restart inside ONE invocation with full provider
  recreation. A literal OS-process kill (`am force-stop` + relaunch)
  remains a manual-verification item — see §7.
- **Pull-to-refresh gesture is flaky on this device/harness**: neither
  `fling` nor `drag` reliably trips `RefreshIndicator` (verified via
  missing `RefreshProgressIndicator`). `_pullToRefresh` attempts the real
  gesture, detects the absent indicator, and falls back to calling
  `notifier.refresh()` — the same code path — so state verification stays
  deterministic. The gesture itself remains widget-tested.
- Widget-test `pumpEventQueue` hangs on pending SnackBar timers; widget
  tests use `runAsync` turns (`flushSaves` helper) — pre-existing note.

## 6. Offline / Connectivity

- The offline *simulation* path (connectivity probe → `connectionError` →
  `NetworkFailure` → error state + Retry) is covered by adapter,
  repository, notifier, and widget tests.
- On-device, connectivity_plus returns `[wifi]`/`[mobile]` correctly
  (probed directly). Toggling the radio off for a live offline check is a
  manual item (§7); the probe now does a fresh `checkConnectivity()` per
  request so an offline start cannot race ahead of detection.

## 7. Manual Verification Still Required (Phase 16 / owner)

1. Literal process kill: mark notices read → swipe-away/force-stop →
   relaunch → confirm read state + no 'New' badges.
2. Radio-off offline: enable airplane mode → launch → error state →
   disable → Retry → list loads.
3. Screen-reader pass (TalkBack) on swipe alternative, badges, filters.
4. Visual/wireframe fidelity + screenshots + 30s recording (Phase 16).
5. Theme switch on device (session-scoped by design; persistence is a
   documented Phase-16 candidate).

## 8. Architecture & Regression Gate (Phase 13)

- `fvm flutter analyze` → **No issues found**.
- Strict-stateless compliance test → **PASS** (0 project-owned stateful
  widgets; regex compliance test remains a supplement to manual review).
- Exactly one route; exactly 12 bilingual notices; original five starter
  records preserved; no real backend/external requests; no new
  dependencies; no APK/AAB builds; no git operations.
