import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/repositories/notice_repository.dart';
import '../../domain/usecases/get_notices.dart';
import '../../domain/usecases/mark_all_notices_read.dart';
import '../../domain/usecases/mark_notice_read.dart';
import '../../domain/usecases/mark_notice_unread.dart';
import '../states/notice_filter.dart';
import '../states/notices_state.dart';

part 'notices_notifier.g.dart';

/// Pending-op keys: `op:<id>` for individual saves (either direction),
/// `bulk` for mark-all.
const _bulkKey = 'bulk';
String _opKey(String id) => 'op:$id';

/// Authoritative notices ViewModel. Single owner of the notice collection,
/// filter, category selection, expansion, pending ops, undo offers, and
/// recoverable failures.
///
/// Concurrency strategy (Phase 09, extended for BF02 bidirectional ops):
/// - Mutations are serialized through [_opQueue]: at most one save executes
///   at a time, so snapshots can never overlap and rollback is always safe.
/// - `pendingOps` guards duplicate requests (double taps, repeated Retry,
///   repeated gestures, stale Undo).
/// - `_fetchEpoch` discards stale GET responses. Read-flag merging is
///   revision-aware: local flags win for ids with pending ops, for ids whose
///   op completed after the GET was issued ([_saveSeq] race), and local state
///   is otherwise preferred; ids in [_uncertainIds] (failed ops whose commit
///   outcome is unknown) take fresh server truth so a lost-response commit is
///   reconciled instead of blindly rolled back.
/// - `bulk` pending blocks new individual saves (the bulk covers them);
///   individual pending ops do NOT block bulk — its execution-time snapshot
///   simply excludes already-read ids.
@Riverpod(keepAlive: true)
class NoticesNotifier extends _$NoticesNotifier {
  NoticeRepository? _repo;
  GetNotices? _getNotices;
  MarkNoticeRead? _markRead;
  MarkNoticeUnread? _markUnread;
  MarkAllNoticesRead? _markAll;
  Object? _lastRepo;
  int _fetchEpoch = 0;
  int _saveSeq = 0;
  int _fetchSaveSeq = 0;
  bool _fetchInFlight = false;
  bool _reconcilePending = false;
  bool _disposed = false;
  Future<void> _opQueue = Future<void>.value();

  /// Ids whose last mutation failed with an uncertain commit outcome. The
  /// next successful fetch applies server truth to these ids (reconcile).
  final Set<String> _uncertainIds = <String>{};

  /// Per-notice mutation revision (Phase 13 ABA fix). Incremented every
  /// time an accepted operation changes a notice's read flag — individual
  /// toggles, undos, retries, and bulk-affected ids. [UndoInfo.revision]
  /// pins a token to the exact operation generation that created it, so
  /// read → unread → read can never revalidate an obsolete Undo.
  final Map<String, int> _revisions = <String, int>{};

  int _revisionOf(String id) => _revisions[id] ?? 0;

  void _bumpRevision(String id) => _revisions[id] = _revisionOf(id) + 1;

  /// Ids whose failure was marked during the currently relevant fetch —
  /// cleared from [_uncertainIds] once that fetch resolves.
  Set<String> _fetchUncertainSnapshot = const <String>{};

  @override
  NoticesUiState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);

    final repoAsync = ref.watch(noticeRepositoryProvider);
    return repoAsync.when(
      loading: () => const NoticesUiState(status: NoticesStatus.loading),
      error: (error, _) => NoticesUiState(
        status: NoticesStatus.error,
        loadFailure: _asFailure(error),
      ),
      data: (repo) {
        _repo = repo;
        _getNotices ??= GetNotices(repo);
        _markRead ??= MarkNoticeRead(repo);
        _markUnread ??= MarkNoticeUnread(repo);
        _markAll ??= MarkAllNoticesRead(repo);
        if (!identical(_lastRepo, repo)) {
          _lastRepo = repo;
          // Defer past build() — state= is illegal during build.
          unawaited(Future<void>(_fetch));
        }
        return const NoticesUiState(status: NoticesStatus.loading);
      },
    );
  }

  Failure _asFailure(Object error) =>
      error is Failure ? error : UnknownFailure(message: error.toString());

  // ------------------------------------------------------------------ fetch

  Future<void> _fetch({bool isRefresh = false}) async {
    if (_disposed || _fetchInFlight) return;
    final getNotices = _getNotices;
    if (getNotices == null) return;
    _fetchInFlight = true;
    final epoch = ++_fetchEpoch;
    // Snapshot the mutation clock + uncertain set at issue time: responses
    // are merged against the world as it was when the GET was sent.
    _fetchSaveSeq = _saveSeq;
    _fetchUncertainSnapshot = Set.of(_uncertainIds);
    state = state.copyWith(
      status: isRefresh && state.hasLoaded
          ? NoticesStatus.refreshing
          : NoticesStatus.loading,
      loadFailure: null,
    );
    final result = await getNotices();
    _fetchInFlight = false;
    if (_disposed || epoch != _fetchEpoch) return;

    result.fold(
      onSuccess: (fresh) {
        // This fetch was issued after the uncertain marks it snapshotted —
        // server truth has now been applied to them.
        _uncertainIds.removeAll(_fetchUncertainSnapshot);
        state = state.copyWith(
          status: NoticesStatus.ready,
          hasLoaded: true,
          notices: _mergeReadFlags(fresh),
          loadFailure: null,
          expandedIds: _pruneIds(state.expandedIds, fresh),
          temporarilyVisibleIds: _pruneIds(state.temporarilyVisibleIds, fresh),
        );
      },
      onFailure: (failure) {
        // Refresh failure keeps existing data + surfaces failure for retry;
        // initial failure shows the full error state.
        state = state.copyWith(
          status: state.hasLoaded ? NoticesStatus.ready : NoticesStatus.error,
          hasLoaded: state.hasLoaded,
          loadFailure: failure,
        );
      },
    );

    // A save failure during this fetch may have committed server-side after
    // the GET was processed — run one follow-up reconcile fetch.
    if (_reconcilePending && !_disposed) {
      _reconcilePending = false;
      unawaited(_fetch(isRefresh: true));
    }
  }

  /// Revision-aware read-flag merge (replaces the Phase 09 OR-merge, which
  /// could not represent read → unread). Per fresh notice:
  /// - unknown locally → server flag;
  /// - pending op covers the id → local intent flag;
  /// - a save completed after this GET was issued → local flag (the GET may
  ///   predate that commit; this also shields uncertain ids from a stale
  ///   reconcile response racing a newer committed mutation);
  /// - otherwise → server flag — which is also how ids in
  ///   [_uncertainIds] (failed ops with unknown commit outcome) get
  ///   reconciled to authoritative truth in BOTH directions.
  /// Fresh content fields always come from the server; only `isRead` merges.
  List<Notice> _mergeReadFlags(List<Notice> fresh) {
    final localById = {for (final n in state.notices) n.id: n};
    final saveRaced = _saveSeq != _fetchSaveSeq;
    return [
      for (final n in fresh)
        if (_mergePrefersLocal(n.id, localById, saveRaced))
          localById[n.id]!
        else
          n,
    ];
  }

  /// Per-id merge decision — see [_mergeReadFlags] for the rule order.
  /// A save/GET race ([saveRaced]) takes precedence over uncertainty so a
  /// newer committed mutation is never overwritten by a possibly-stale
  /// reconcile response; the uncertain id simply stays marked until a
  /// clean fetch resolves it (eventual authoritative consistency).
  bool _mergePrefersLocal(
    String id,
    Map<String, Notice> localById,
    bool saveRaced,
  ) {
    if (!localById.containsKey(id)) return false;
    if (state.pendingOps.contains(_opKey(id)) ||
        state.pendingOps.contains(_bulkKey)) {
      return true;
    }
    return saveRaced;
  }

  Set<String> _pruneIds(Set<String> ids, List<Notice> notices) {
    final valid = {for (final n in notices) n.id};
    return ids.where(valid.contains).toSet();
  }

  /// Public refresh entry (pull-to-refresh / Retry). No-ops while a fetch is
  /// already in flight — the in-flight response is the freshest anyway.
  Future<void> refresh() => _fetch(isRefresh: true);

  /// Retries the initial/refresh load. When the failure came from the
  /// infrastructure chain (hydration/repository), invalidates the root so the
  /// whole runtime is rebuilt; otherwise refetches.
  void retryLoad() {
    if (state.loadFailure != null && _repo == null) {
      ref.invalidate(noticeRepositoryProvider);
      return;
    }
    unawaited(_fetch(isRefresh: state.hasLoaded));
  }

  // ------------------------------------------------------- filter / expand

  void setFilter(NoticeFilter filter) {
    if (filter.runtimeType == state.filter.runtimeType) return;
    state = state.copyWith(
      filter: filter,
      // Leaving the Unread filter releases temporarily retained cards.
      temporarilyVisibleIds: filter is FilterUnread
          ? state.temporarilyVisibleIds
          : const <String>{},
    );
  }

  /// BF01: selects the category dimension. `null` = All categories. Combined
  /// with the read-status filter via [NoticesUiState.visibleNotices]; kept
  /// independent so it survives refresh/locale/theme changes.
  void setCategory(NoticeCategory? category) {
    if (category == state.selectedCategory) return;
    state = state.copyWith(selectedCategory: category);
  }

  /// Expands/collapses a notice in place. Expanding an unread notice also
  /// starts the optimistic mark-as-read flow (FR04/FR05) — expansion never
  /// marks a notice unread.
  void toggleExpanded(String id) {
    if (state.expandedIds.contains(id)) {
      state = state.copyWith(
        expandedIds: {...state.expandedIds}..remove(id),
        temporarilyVisibleIds: {...state.temporarilyVisibleIds}..remove(id),
      );
      return;
    }
    final notice = _noticeById(id);
    if (notice == null) return;
    state = state.copyWith(
      expandedIds: {...state.expandedIds, id},
      temporarilyVisibleIds: state.filter is FilterUnread && !notice.isRead
          ? {...state.temporarilyVisibleIds, id}
          : state.temporarilyVisibleIds,
    );
    if (!notice.isRead) _startIndividualToggle(id, true);
  }

  Notice? _noticeById(String id) {
    for (final n in state.notices) {
      if (n.id == id) return n;
    }
    return null;
  }

  // ------------------------------------------------------ optimistic saves

  /// BF02: swipe/button entry point. Toggles read status optimistically and
  /// returns an [UndoInfo] token for the UI's Undo offer, or null when the
  /// toggle was rejected (unknown id, pending op, already in target state).
  /// Expansion-driven reads do NOT produce undo tokens.
  UndoInfo? toggleReadStatus(String id) {
    final notice = _noticeById(id);
    if (notice == null) return null;
    final target = !notice.isRead;
    if (!_startIndividualToggle(id, target)) return null;
    final token = UndoInfo(
      noticeId: id,
      restoreIsRead: notice.isRead,
      expectedCurrent: target,
      revision: _revisionOf(id),
    );
    state = state.copyWith(undoTokens: [...state.undoTokens, token]);
    return token;
  }

  /// BF02 Undo: restores the exact pre-gesture status through the canonical
  /// mutation pipeline. Stale-action protection: rejected when the notice's
  /// current flag no longer equals [UndoInfo.expectedCurrent], when its
  /// operation [UndoInfo.revision] no longer matches (ABA protection —
  /// read → unread → read invalidates the oldest token even though the
  /// flag coincidentally matches again), or while any op covers the id.
  /// Undo conflicts resolve first-come-first-served by the serialized op
  /// queue — a stale token simply no-ops.
  void undoReadToggle(UndoInfo token) {
    final notice = _noticeById(token.noticeId);
    if (notice == null ||
        notice.isRead != token.expectedCurrent ||
        _revisionOf(token.noticeId) != token.revision) {
      return;
    }
    _startIndividualToggle(token.noticeId, token.restoreIsRead);
  }

  /// Applies an optimistic individual read/unread and enqueues the canonical
  /// save. Returns false when rejected by guards (idempotent no-op).
  bool _startIndividualToggle(String id, bool targetIsRead) {
    final notice = _noticeById(id);
    if (notice == null ||
        notice.isRead == targetIsRead ||
        state.pendingOps.contains(_bulkKey) ||
        state.pendingOps.contains(_opKey(id))) {
      return false;
    }
    _bumpRevision(id);
    state = state.copyWith(
      notices: _setRead(state.notices, id, targetIsRead),
      pendingOps: {...state.pendingOps, _opKey(id)},
    );
    _enqueue(() => _runIndividual(id, targetIsRead));
    return true;
  }

  /// Optimistic Mark all read. Snapshot is taken at call time; serialized
  /// execution guarantees nothing else mutates the affected ids in between.
  void markAllRead() {
    if (!state.canMarkAllRead) return;
    final affected = state.notices.where((n) => !n.isRead).toList();
    if (affected.isEmpty) return;
    for (final n in affected) {
      _bumpRevision(n.id);
    }
    state = state.copyWith(
      notices: [for (final n in state.notices) n.copyWith(isRead: true)],
      pendingOps: {...state.pendingOps, _bulkKey},
      temporarilyVisibleIds: const <String>{},
    );
    _enqueue(() => _runBulkRead([for (final n in affected) n.id]));
  }

  Future<void> _runIndividual(String id, bool targetIsRead) async {
    if (_disposed) return;
    final Result<Notice> result;
    if (targetIsRead) {
      final markRead = _markRead;
      if (markRead == null) return;
      result = await markRead(id);
    } else {
      final markUnread = _markUnread;
      if (markUnread == null) return;
      result = await markUnread(id);
    }
    if (_disposed) return;
    result.fold(
      onSuccess: (notice) {
        _saveSeq++;
        state = state.copyWith(
          notices: _upsert(state.notices, notice),
          pendingOps: _withoutPending(_opKey(id)),
          saveFailures: _withoutSaveFailure(
            (f) =>
                !f.isBulk && f.noticeId == id && f.targetIsRead == targetIsRead,
          ),
        );
      },
      onFailure: (_) {
        // Roll back only if the optimistic flag is still present — never
        // clobber a newer value. The id is marked uncertain so the follow-up
        // reconcile fetch can restore a lost-response commit in either
        // direction instead of trusting this rollback blindly.
        _uncertainIds.add(id);
        state = state.copyWith(
          notices: [
            for (final n in state.notices)
              n.id == id && n.isRead == targetIsRead
                  ? n.copyWith(isRead: !targetIsRead)
                  : n,
          ],
          pendingOps: _withoutPending(_opKey(id)),
          saveFailures: [
            ...state.saveFailures,
            SaveFailureInfo.individual(id, targetIsRead: targetIsRead),
          ],
        );
        _reconcileAfterSaveFailure();
      },
    );
  }

  Future<void> _runBulkRead(List<String> affectedIds) async {
    final markAll = _markAll;
    if (markAll == null || _disposed) return;
    final result = await markAll();
    if (_disposed) return;
    result.fold(
      onSuccess: (_) {
        _saveSeq++;
        state = state.copyWith(
          pendingOps: _withoutPending(_bulkKey),
          saveFailures: _withoutSaveFailure((f) => f.isBulk),
        );
      },
      onFailure: (_) {
        final affected = affectedIds.toSet();
        state = state.copyWith(
          notices: [
            for (final n in state.notices)
              affected.contains(n.id) && n.isRead
                  ? n.copyWith(isRead: false)
                  : n,
          ],
          pendingOps: _withoutPending(_bulkKey),
          saveFailures: [...state.saveFailures, const SaveFailureInfo.bulk()],
        );
        // Bulk failure outcome is uncertain for every affected id — a
        // lost-response commit would have read ALL of them.
        _uncertainIds.addAll(affectedIds);
        _reconcileAfterSaveFailure();
      },
    );
  }

  /// A failed save may have committed server-side before the response was
  /// lost (cancellation/timeout after the adapter's persist-before-publish
  /// boundary). Refreshing reconciles local flags against authoritative
  /// state instead of trusting the rollback blindly. Deduped by
  /// `_fetchInFlight`; failures here only set `loadFailure` on ready state.
  void _reconcileAfterSaveFailure() {
    if (_disposed || !state.hasLoaded) return;
    if (_fetchInFlight) {
      _reconcilePending = true;
      return;
    }
    unawaited(_fetch(isRefresh: true));
  }

  List<SaveFailureInfo> _withoutSaveFailure(
    bool Function(SaveFailureInfo) matches,
  ) => [
    for (final f in state.saveFailures)
      if (!matches(f)) f,
  ];

  void _enqueue(Future<void> Function() op) {
    _opQueue = _opQueue.then((_) => op()).catchError((_) {});
  }

  Set<String> _withoutPending(String key) => {...state.pendingOps}..remove(key);

  List<Notice> _setRead(List<Notice> notices, String id, bool isRead) => [
    for (final n in notices) n.id == id ? n.copyWith(isRead: isRead) : n,
  ];

  List<Notice> _upsert(List<Notice> notices, Notice updated) => [
    for (final n in notices) n.id == updated.id ? updated : n,
  ];

  // ------------------------------------------------------------------ retry

  /// Consumes the oldest unconsumed save failure after the UI presented it.
  /// Entries stay queued so back-to-back failures each get their own effect.
  void consumeSaveFailure() {
    if (state.saveFailures.isNotEmpty) {
      state = state.copyWith(saveFailures: state.saveFailures.sublist(1));
    }
  }

  /// BF02: consumes the oldest unconsumed undo offer after the UI presented
  /// its snackbar. The captured [UndoInfo] in the snackbar action remains
  /// valid for stale-checking even after consumption.
  void consumeUndoToken() {
    if (state.undoTokens.isNotEmpty) {
      state = state.copyWith(undoTokens: state.undoTokens.sublist(1));
    }
  }

  /// Retries a failed save. [target] is the exact [SaveFailureInfo] the UI
  /// captured for its snackbar — it need not still be queued (the UI consumes
  /// entries when presenting them). Re-validates through the normal guards,
  /// so if state already moved on (e.g. a bulk read succeeded) it's a safe
  /// no-op. Individual retries preserve the failed direction (read or
  /// unread). Falls back to the oldest queued failure when omitted.
  void retrySave([SaveFailureInfo? target]) {
    final failure = target ?? state.saveFailure;
    if (failure == null) return;
    state = state.copyWith(
      saveFailures: _withoutSaveFailure((f) => identical(f, failure)),
    );
    if (failure.isBulk) {
      markAllRead();
    } else if (failure.noticeId != null) {
      _startIndividualToggle(failure.noticeId!, failure.targetIsRead);
    }
  }
}

/// Derived: notices visible under the active filter (incl. temporary
/// expanded-read retention under Unread). Never duplicated state.
@riverpod
List<Notice> visibleNotices(Ref ref) =>
    ref.watch(noticesProvider).visibleNotices;

/// Derived: reactive unread badge count.
@riverpod
int unreadCount(Ref ref) => ref.watch(noticesProvider).unreadCount;
