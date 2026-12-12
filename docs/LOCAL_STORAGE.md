# Notice 101 — Local Storage (Read-State Persistence)

Strategy: **SharedPreferences** — one key, JSON payload. No database, no duplicate
cache. The mock adapter's in-memory map is the runtime source of truth; prefs is its
durable mirror, written only on confirmed success.

## 1. Schema

| Key | Type | Content |
|-----|------|---------|
| `notice_101.read_ids.v1` | String (JSON) | `{"read_ids": ["n_002","n_004",…]}` — ids with `is_read=true` |

- Versioned key suffix allows future schema migration.
- Only `true` flags stored; absent id ⇒ unread. Payload stays tiny (≤12 ids).
- Storage location: `ReadStateStore` (`core/storage/read_state_store.dart`) — the only
  class touching SharedPreferences; consumed by bootstrap (read) and repository impl
  (write). Preferences instance injected via provider for test overrides.

## 2, 3. Lifecycle

**Hydration (startup):**
1. `bootstrap()` → `ReadStateStore.readAll()` → `Set<String>` of read ids.
2. Passed as `initialReadIds` override → `MockHttpAdapter` seeds its in-memory map:
   `is_read = id ∈ initialReadIds` for every dataset record.
3. First `GET /notices` therefore already reflects persisted state — mock memory and
   durable storage start consistent.

**Individual save:** POST success → repository calls `store.add(id)` → prefs updated.
**Bulk save:** POST read-all success → `store.addAll(currentUnreadIds)` (or replace with
full known-read set — final form decided in Phase 08; semantics identical).

## 4. Consistency Rules

- Writes happen **only after** a successful POST response — failed/rolled-back ops never
  persist wrong flags (FR07/FR10).
- Mock memory updates inside the adapter on POST success; repository persistence write
  follows immediately. If prefs write fails → `StorageFailure`: session state remains
  correct (memory authoritative for the session), error surfaced via snackbar/log —
  never silently swallowed.
- Obsolete ids (persisted id no longer in dataset): ignored during hydration; pruned on
  next successful bulk write. No crash, no phantom badges.
- App terminated mid-operation: only *completed* POSTs were persisted; in-flight
  optimistic state is memory-only → next launch shows last committed truth. Correct
  by design (no partial writes — single JSON value written atomically via
  `setString`).
- Refresh/GET never writes prefs — persistence is save-driven only.

## 5. Failure Handling & Recovery

- Corrupt JSON in prefs → treat as empty set, log warning, continue (self-healing).
- `SharedPreferences` plugin failure → `StorageFailure`; app remains usable.
- Test isolation: `SharedPreferences.setMockInitialValues({})` per test; no real disk
  state leaks between tests.

## 6. Verification Plan

Unit: schema round-trip, corrupt payload, obsolete ids, add/addAll idempotency.
Integration: mark read → kill/restart app → flag still read; failed save (debug flag)
→ restart → still unread; bulk read → restart → all read.
