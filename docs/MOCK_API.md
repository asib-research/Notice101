# Notice 101 — Mock API & Dataset

Local-only fake API. No server, no keys, no real data. Implementation planned for
Phase 07; this document fixes the contract and behavior.

## 1. Transport Design

- Dio `HttpClientAdapter` implementation (`MockHttpAdapter`) — Dio-compatible per brief
  ("Dio mock adapter is a good way"). All four routes answered in-process.
- Dataset loaded once from `assets/data/notices.json` via `rootBundle` at datasource
  init; parsed into DTOs. Bundled JSON is **never mutated at runtime**.
- Authoritative read state: in-memory `Map<String,bool>` inside the adapter, seeded at
  construction from persisted ids (LOCAL_STORAGE.md). Every successful POST mutates it,
  so subsequent GETs reflect prior saves (brief requirement).

## 2. Endpoint Contracts (official)

| Call | Returns | Notes |
|------|---------|-------|
| `GET /notices` | `200 {server_time, notices:[…]}` | All notices |
| `GET /notices?filter=unread` | `200` same shape | Only `is_read:false` |
| `POST /notices/{id}/read` | `200 {id, is_read:true}` | Marks one read |
| `POST /notices/read-all` | `200 {updated:<count>}` | Marks all read |

`server_time`: ISO-8601 UTC timestamp generated per response (deterministic tests may
inject a clock).

Unknown paths/methods → `404` DioException-shaped error → `ServerFailure`.

## 3. Delays, Failures, Offline (approved decisions TD-01/04/05)

- GET delay: **5000 ms** (explicit loading-state requirement).
- POST delay: **500 ms**.
- Delays implemented as injected `Duration`s so tests can shorten them legitimately.
- Deterministic one-shot flags (`DebugFlags`, Riverpod-managed):
  - `failNextLoad` → next GET returns connection/500 error **once**, then auto-resets.
  - `failNextSave` → next POST returns error **once**, then auto-resets.
  - `emptyResponse` → next GET returns `{server_time, notices:[]}` until toggled off
    (equivalent to "comment out the mock response" per brief).
- Offline: connectivity_plus stream consulted by adapter/repository; offline →
  `DioExceptionType.connectionError` → `NetworkFailure`; recovers on reconnect + Retry.
- Ordering: connectivity check → one-shot failure check → delay → response.
  (Offline takes precedence so the "turn off internet" demo is reliable.)

## 4. Failure Mapping (typed)

| Condition | Failure type |
|-----------|--------------|
| Offline / connection error | `NetworkFailure` (retryable) |
| HTTP 4xx/5xx from mock | `ServerFailure` (retryable) |
| Malformed JSON/DTO parse | `ParseFailure` (non-retryable) |
| Unknown notice id on POST | `NotFoundFailure`→ mapped `ServerFailure` |
| Persistence write failure | `StorageFailure` (see LOCAL_STORAGE.md) |
| Anything else | `UnknownFailure` |

UI never shows raw errors — notifier maps failures to localized snackbar/state copy.

## 5. Dataset

Exactly **12** fictional bilingual notices. Preserve supplied records (semantics
intact; only confirmed extraction artifacts corrected — each correction logged in
TECHNICAL_DECISIONS.md at implementation):

| id | category | title_en | is_read (initial) |
|----|----------|----------|-------------------|
| n_001 | classes | Class rescheduled | false |
| n_002 | general | Holiday notice | true |
| n_003 | exams | Exam reminder | false |
| n_004 | general | App update available | true |
| n_005 | classes | Live class recording available | true |

Seven additional records (n_006–n_012) to be authored in Phase 07 across
classes/exams/general with deterministic mixed read flags (target ~4 unread total
including n_001/n_003 so badge + caught-up flows are demonstrable). Optional
`attachment_url` field reserved for BF03 — only added if bonus approved.

Fields per record: `id, category, title_en, title_bn, body_en, body_bn,
published_at, is_read` (+ optional `attachment_url`).

## 6. Timestamp Normalization (decision TD-pending → resolved here)

`published_at` values are time-only `HH:mm:ss` (e.g. `"09:45:00"`) — no dates exist in
the source, so none are invented. Strategy:

- Store raw string in DTO/entity (no fake dates).
- Display: parse `HH:mm:ss` → localize via `DateFormat.Hm()` (easy_localization locale)
  → e.g. EN "9:45 AM", BN per locale formatting. Invalid/missing → hide metadata
  gracefully rather than crash.
- Ordering: preserve asset order (no sort — time-only values can't produce a reliable
  chronological order across days). Documented decision; revisit only if reviewer asks.
