# Notice 101 — Local Storage (Read-State Persistence)

Strategy: **SharedPreferences** — one key, JSON payload. No database, no duplicate
cache. The mock adapter's in-memory read set is the runtime source of truth; prefs
is its durable mirror, committed *before* the in-memory state is published.

Status: **implemented (Phase 08)** — `lib/core/storage/read_state_store.dart`,
`lib/features/notices/data/datasources/mock_http_adapter.dart` (persist path),
`lib/features/notices/data/notice_runtime.dart` (hydration).

## 1. Schema

| Key | Type | Content |
|-----|------|---------|
| `notice_101.read_ids.v1` | String (JSON) | `{"read_ids": ["n_001","n_002",…]}` — sorted, deduplicated ids with `is_read=true` |

- Versioned key suffix allows future schema migration.
- Only `true` flags stored; absent id ⇒ unread. Payload stays tiny (≤12 ids).
- Deterministic encoding: ids sorted before serialization.
- `ReadStateStore` (contract) + `SharedPreferencesReadStateStore` (impl) in
  `core/storage/` — the only classes touching SharedPreferences. The prefs
  instance is constructor-injected for test overrides
  (`SharedPreferences.setMockInitialValues` in tests).

## 2. Hydration (startup)

`loadNoticeBootstrap({store, datasetLoader})` → `Result<NoticeBootstrap>`:

1. Load + parse `assets/data/notices.json` (injectable loader for tests).
2. Validate the full dataset through `NoticeMapper` — corrupt asset fails at
   bootstrap with `ParseFailure`, not at first fetch.
3. `store.readReadIds()` → persisted id set.
4. Reconcile: `readIds = persisted ∩ valid dataset ids` (obsolete ids dropped).
5. Composition root (Phase 09) constructs
   `MockHttpAdapter(notices, initialReadIds: readIds, store: store, ...)`.

First `GET /notices` therefore already reflects persisted state. Repeated
initialization preserves committed flags because they were persisted on save.
Storage read failure or corrupt payload → `FailureResult` (never silently empty).

## 3. Durable Save Flow (commit boundary)

On `POST /notices/{id}/read` and `POST /notices/read-all`:

1. Route + delay + one-shot failure checks (unchanged).
2. Build **candidate** read-id set (current ∪ new ids / all dataset ids).
3. `store.saveReadIds(candidate)` — single atomic `setString` write.
4. **Only on success** publish candidate to adapter memory, then respond 200.
5. Storage failure → HTTP 500 `{"error":"storage_failure"}` → repository maps to
   `StorageFailure`; memory unchanged, previous durable state intact.

- Mutations are serialized through the adapter's `_mutationQueue` — concurrent
  individual/bulk saves compose as sequential read-modify-write cycles; no lost
  updates.
- `updated` count for read-all is computed inside the serialized section.
- Idempotent: re-reading an already-read id rewrites the same set — harmless.
- Cancellation during the injected delay aborts before any persistence. If a
  request is cancelled *after* the durable write, the commit stands — the op is
  NOT reported as rolled back (documented boundary; no crash-atomicity claimed
  beyond SharedPreferences `setString` semantics).
- API-simulated failures (one-shot flags, offline) never reach the store.

## 4. Consistency Rules

- Writes happen **before** in-memory publish and only for successful POSTs —
  failed/rolled-back ops never persist wrong flags (FR07/FR10).
- Obsolete ids are dropped at hydration; the next successful save writes only
  valid ids, pruning them durably.
- App terminated mid-operation: only *completed* persist+publish cycles survive;
  in-flight state is memory-only → next launch shows last committed truth.
- GET/refresh never writes prefs — persistence is save-driven only.
- No transactional/crash-proof guarantees beyond SharedPreferences: a process
  kill between `setString` and memory publish could leave storage ahead of
  memory for that one op — acceptable, self-consistent on next launch (storage
  wins via hydration).

## 5. Failure Handling

- Corrupt JSON / wrong payload shape → `ParseFailure` at read (surfaced, not
  self-healed silently).
- Plugin I/O failure → `StorageFailure` on read or write.
- Write returning `false` → `StorageFailure`.
- Test isolation: `SharedPreferences.setMockInitialValues` per test; fake
  `ReadStateStore` doubles for failure/concurrency injection.

## 6. Verification

Unit (Phase 08, all passing): schema round-trip, deterministic ordering,
corrupt/malformed payloads, first-launch empty, obsolete-id reconciliation,
save-before-publish ordering, storage-failure rollback of memory, API-failure
no-write, concurrent-save serialization, cancellation boundary, simulated
restart via fresh store/adapter. Device process-restart verification remains
scheduled for Phase 13 integration tests.

Phase 09 boundary note: the presentation layer (noticesProvider and below)
never touches ReadStateStore or SharedPreferences directly — all read-state
access flows through the mock adapter inside the repository chain. UI retry
and refresh operate on domain state only; durable writes remain exclusively
the adapter's persist-before-publish commit boundary.


## 7. Phase 12 — bidirectional read state (BF02)

Schema is UNCHANGED (`notice_101.read_ids.v1` → `{"read_ids": [...]}`)
but semantics are now precise: the persisted set is the COMPLETE
effective read-id set — an absent id means unread (never-read OR
explicitly un-read). This makes un-read of originally-read notices and
Undo persistence work across restarts.

- `readReadIds` now returns `Success(null)` when the key is entirely
  missing — distinct from `Success({})` (intentionally empty =
  everything unread). Missing ⇒ dataset `is_read` defaults; present ⇒
  authoritative.
- Migration: v1 payloads written by earlier phases already contain the
  full effective set (every save wrote the complete `_readIds`), so
  they load unchanged — zero transformation, verified by the updated
  hydration test. Corrupt-payload => ParseFailure behavior unchanged.
- Adapter seeding: new `persistedReadIds` constructor param is
  authoritative when non-null; `initialReadIds` remains the additive
  test seam used when no persisted state exists.
