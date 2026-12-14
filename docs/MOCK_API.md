# Notice 101 — Mock API & Dataset

Local-only fake API. No server, no keys, no real data. **Implemented in Phase 07**
(`lib/features/notices/data/`); this document is the contract of record.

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
  `DioExceptionType.connectionError` → `NetworkFailure`; recovers on reconnect +
  Retry. Implementation: the adapter takes an injectable
  FutureOr<bool> Function() isOnline probe, wired in app_providers to
  Connectivity().checkConnectivity() directly per request (Phase 13: the
  earlier StreamProvider-backed probe's .future never completed without an
  active listener — a real device defect caught by integration testing; the
  provider was removed). Phase 10 review made the probe async. It simulates
  the offline signal
  only; it does NOT prove real
  internet reachability. Connectivity changes never auto-retry failed
  mutations — recovery requires an explicit user Retry/refresh.
- Ordering: connectivity check → one-shot failure check → delay → response.
  (Offline takes precedence so the "turn off internet" demo is reliable.)

## 4. Failure Mapping (typed)

| Condition | Failure type |
|-----------|--------------|
| Offline / connection error | `NetworkFailure` (retryable) |
| HTTP 4xx/5xx from mock | `ServerFailure` (retryable) |
| Malformed JSON/DTO parse | `ParseFailure` (non-retryable) |
| Unknown notice id on POST | HTTP 404 → `ServerFailure` (statusCode 404) |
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

Seven additional records (n_006–n_012) authored in Phase 07 across
classes/exams/general — 5 unread total (n_001, n_003, n_006, n_008, n_010),
7 read. Optional `attachment_url` field reserved for BF03 — not added.

Implemented dataset (`assets/data/notices.json`, schema `{"notices": [...]}`):

| id | category | title_en | is_read |
|----|----------|----------|---------|
| n_001 | classes | Class rescheduled | false |
| n_002 | general | Holiday notice | true |
| n_003 | exams | Exam reminder | false |
| n_004 | general | App update available | true |
| n_005 | classes | Live class recording available | true |
| n_006 | exams | Chemistry practical exam schedule | false |
| n_007 | classes | Assignment submission deadline | true |
| n_008 | general | Library closed for maintenance | false |
| n_009 | exams | Result publication date | true |
| n_010 | classes | New live class timetable | false |
| n_011 | general | Sports day next week | true |
| n_012 | exams | Study room opens for finals | true |

**Source-derived Bangla corrections (Phase 08, owner-supplied authoritative
extraction):** all five supplied records' title_bn/body_bn replaced with
verified source values — n_001 "ক্লাসের সময় পরিবর্তন", n_002 "ছুটির বিজ্ঞপ্তি",
n_003 "পরীক্ষার অনুস্মারক" / "…প্রস্তুত থাকুন।", n_004/n_005 confirmed. Only
PDF spacing artifacts were normalized; no wording guesses remain.

Fields per record: `id, category, title_en, title_bn, body_en, body_bn,
published_at, is_read` (+ optional `attachment_url`).

## 6. Timestamp Normalization (decision TD-pending → resolved here)

`published_at` values are time-only `HH:mm:ss` (e.g. `"09:45:00"`) — no dates exist in
the source, so none are invented. Strategy:

- Store raw string in DTO/entity (no fake dates).
- Display: parse `HH:mm:ss` → `MaterialLocalizations.formatTimeOfDay`
  (implemented Phase 10 — locale-aware via the active MaterialLocalizations,
  equivalent to `DateFormat.Hm()` without a direct intl dependency) → e.g.
  EN "9:45 AM", BN per locale formatting. Invalid/missing → hide metadata
  gracefully rather than crash.
- Ordering: preserve asset order (no sort — time-only values can't produce a reliable
  chronological order across days). Documented decision; revisit only if reviewer asks.

## 7. Debug Demonstration (Phase 10)

Debug builds show a flask icon (`DebugMockControlsButton`, top-right of the
Notices header; absent in release). The sheet drives the SAME
`MockDebugControls` instance the adapter uses:

- **Loading state** — visible on every cold start/refresh for the full ~5s
  GET delay; skeleton rows render throughout.
- **Empty state** — enable "empty response" then pull-to-refresh → empty
  dataset view (`AppEmptyState`). Disable to restore.
- **Error state** — enable "fail next load once" then pull-to-refresh →
  error view; the following attempt succeeds (one-shot).
- **Rollback + Retry** — enable "fail next save once", then tap an unread
  notice (or Mark all read) → optimistic update rolls back, unread
  appearance/count restored, dark snackbar with Retry appears; Retry
  re-attempts the same operation once.
- **Caught-up** — mark all notices read, then switch to the Unread filter →
  friendly caught-up view.


## 8. Phase 12 Bonus Extension — POST /notices/{id}/unread

Documented bonus endpoint (BF02): identical contract to
`POST /notices/{id}/read` but removes the id from the committed read
set — `{"id": "n_001", "is_read": false}`. Same rules apply: unknown id
=> 404 `unknown_notice`, mutations serialized through the same queue,
persist-before-publish via ReadStateStore, one-shot `failNextSave` flag
consumes on it, `postDelay` honored, connectivity checked first.

## 9. Phase 12 — attachment field (BF03)

Notice records MAY carry `"attachment": {"name": "file.pdf", "type":
"pdf"|"image"|"doc"}`. Optional and backward compatible: records without
it parse unchanged; malformed payloads are ignored by the mapper (no
chip). Display-only — no download/viewer/navigation semantics. The four
official endpoints are unchanged; attachments ride along inside the
existing GET serialization via `dto.toJson()`.
