# Requirements → Test Traceability (Phase 13, updated Phase 14)

Status legend: **Verified** = automated evidence incl. device where marked;
**Pending-device** = implemented + unit/widget verified, device-level check
manual; **Deferred** = intentionally out of scope for this phase.

Automated suite: 209 tests, all passing (Phase 14 coverage pass) (`fvm flutter test`).
Device suite: TECNO KF8 Android 11 — `notices_e2e_test.dart` PASS,
`restart_persistence_test.dart` PASS (2), `connectivity_subscription_test.dart` PASS.

| Req | Requirement | Status | Evidence |
|-----|-------------|--------|----------|
| FR01 | Mock API via repository, local JSON ≈5s delay | Verified | `mock_http_adapter_test`, `notice_repository_impl_test`, `notices_dataset_test`; device load in e2e |
| FR02 | All/Unread chips + reactive unread badge | Verified | `notices_notifier_test`, `notices_view_test`, `phase12_bonus_test`; device filter steps |
| FR03 | Pull-to-refresh | Verified | `notices_view_test`; device `_pullToRefresh` (gesture attempted; notifier.refresh fallback — see TESTING.md §5) |
| FR04 | Tap expands in place, localized body | Verified | `notices_view_test`; device expand + body asserts |
| FR05 | Optimistic mark-read on open | Verified | `notices_notifier_test` |
| FR06 | Optimistic mark-all-read | Verified | `notices_notifier_test`; device mark-all |
| FR07 | Individual/bulk rollback, unrelated preserved | Verified | `notices_notifier_test`, `phase12_bonus_test`; device fail-once→rollback→Retry |
| FR08 | Localized snackbar + Retry, no raw errors | Verified | `notices_view_test`, `phase12_bonus_test`; device error snackbar + Retry |
| FR09 | Double-tap/concurrency protection | Verified | `notices_notifier_test` (pending-op guards, serialization) |
| FR10 | Read state survives restart | Verified | `persistence_test`, `bidirectional_persistence_test`; device `restart_persistence_test` (full provider recreation). Literal OS kill: manual (TESTING.md §7) |
| FR11 | Skeleton for full ~5s initial fetch | Verified | `notices_view_test`; device: skeleton shown, load ≈8s wall incl. real delay |
| FR12 | Empty state (mock response disabled) | Verified | `notices_view_test`; device empty→'No notices yet'→restore |
| FR13 | Error state + Retry, recovers on reconnect | Verified (offline-sim); Pending-device (radio-off) | `mock_http_adapter_test`, `notice_repository_impl_test`, `notices_view_test`; device connectivity probe returns real status. Airplane-mode check manual (TESTING.md §7) |
| FR14 | "You're all caught up" under Unread | Verified | `notices_view_test`; device caught-up assert |
| FR15 | Debug one-shot load/save failure + empty mode | Verified | `mock_http_adapter_test`; device debug sheet armed failNextSave + emptyResponse |
| FR16 | 12 bilingual notices, EN+BN | Verified | `notices_dataset_test`, `notice_dto_test`; device renders both locales |
| FR17 | EN/BN via easy_localization, no hard-coded text | Verified | `preferences_theme_test` (key sync, switching, state preservation); device EN→BN→EN |
| FR18 | Light/dark themes from tokens | Verified (impl); Pending-device (visual) | `app_theme_test`, `contrast_test`, `preferences_theme_test`; on-device visual check Phase 16 |
| FR19 | Mandatory stack & architecture | Verified | `flutter analyze` clean; `stateless_ui_compliance_test` PASS; boundary review |
| BF01 | Category filters (All/Classes/Exams/General) | Verified | `phase12_bonus_test`; device Exams filter + reset |
| BF02 | Swipe read/unread + Undo + accessible alt | Verified | `phase12_bonus_test` (incl. ABA regression), `notices_view_test`; device swipe→undo, fail→Retry, bidirectional restore |
| BF03 | Attachment chip on valid metadata | Verified | `notice_attachment_test` (incl. URL validation); device chip render |

## Phase 13 correctness-gate additions

| Concern | Status | Evidence |
|---------|--------|----------|
| Undo ABA protection | Fixed + Verified | `UndoInfo.revision`, `_revisions` map; `phase12_bonus_test` |
| Persisted-seed authoritative / missing-vs-empty | Fixed + Verified | `persistedReadIds`, `readReadIds` null-vs-`{}`; `bidirectional_persistence_test` |
| Uncertain-commit reconciliation both directions | Fixed + Verified | merge-order simplification; `notices_notifier_test` |
| Attachment URL validation | Fixed + Verified | mapper `_attachment` schema `{name,type,url}`; `notice_attachment_test` |
| Connectivity probe hang (infinite skeleton) | Fixed + Verified | direct `checkConnectivity()`; `connectivity_subscription_test` + e2e on device |
