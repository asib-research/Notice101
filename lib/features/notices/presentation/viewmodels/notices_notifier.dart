import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../../domain/usecases/get_notices.dart';
import '../../domain/usecases/mark_all_notices_read.dart';
import '../../domain/usecases/mark_notice_read.dart';
import '../states/notice_filter.dart';
import '../states/notices_state.dart';

part 'notices_notifier.g.dart';

/// Pending-op keys: `read:<id>` for individual saves, `bulk` for mark-all.
const _bulkKey = 'bulk';
String _readKey(String id) => 'read:$id';

/// Authoritative notices ViewModel. Single owner of the notice collection,
/// filter, expansion, pending ops, and recoverable failures.
///
/// Concurrency strategy (simplified per Phase 09 — see TECHNICAL_DECISIONS):
/// - Mutations are serialized through [_opQueue]: at most one save executes
///   at a time, so snapshots can never overlap and rollback is always safe.
/// - `pendingOps` guards duplicate requests (double taps, repeated Retry).
/// - `_fetchEpoch` discards stale GET responses; refresh merges keep local
///   read flags for ids covered by pending ops.
/// - `bulk` pending blocks new individual saves (the bulk covers them);
///   individual pending ops do NOT block bulk — its execution-time snapshot
///   simply excludes already-read ids.
@Riverpod(keepAlive: true)
class NoticesNotifier extends _$NoticesNotifier {
  NoticeRepository? _repo;
  GetNotices? _getNotices;
  MarkNoticeRead? _markRead;
  MarkAllNoticesRead? _markAll;
  Object? _lastRepo;
  int _fetchEpoch = 0;
  bool _fetchInFlight = false;
  bool _reconcilePending = false;
  bool _disposed = false;
  Future<void> _opQueue = Future<void>.value();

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

  /// Read flags are one-way (unread → read only), so a locally-read flag can
  /// never be legitimately overwritten by a stale GET: `local || fresh` keeps
  /// optimistic AND committed reads even if the GET was processed before the
  /// POST landed. Rollback sets local false, so genuine failures still take
  /// server truth. Pending-op tracking remains for request guards only.
  List<Notice> _mergeReadFlags(List<Notice> fresh) {
    final localById = {for (final n in state.notices) n.id: n};
    return [
      for (final n in fresh)
        if (localById[n.id]?.isRead ?? false) n.copyWith(isRead: true) else n,
    ];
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

  /// Expands/collapses a notice in place. Expanding an unread notice also
  /// starts the optimistic mark-as-read flow (FR04/FR05).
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
    if (!notice.isRead) _startIndividualRead(id);
  }

  Notice? _noticeById(String id) {
    for (final n in state.notices) {
      if (n.id == id) return n;
    }
    return null;
  }

  // ------------------------------------------------------ optimistic saves

  void _startIndividualRead(String id) {
    final notice = _noticeById(id);
    if (notice == null ||
        notice.isRead ||
        state.pendingOps.contains(_bulkKey) ||
        state.pendingOps.contains(_readKey(id))) {
      return;
    }
    state = state.copyWith(
      notices: _setRead(state.notices, id, true),
      pendingOps: {...state.pendingOps, _readKey(id)},
    );
    _enqueue(() => _runIndividualRead(id));
  }

  /// Optimistic Mark all read. Snapshot is taken at call time; serialized
  /// execution guarantees nothing else mutates the affected ids in between.
  void markAllRead() {
    if (!state.canMarkAllRead) return;
    final affected = state.notices.where((n) => !n.isRead).toList();
    if (affected.isEmpty) return;
    state = state.copyWith(
      notices: [for (final n in state.notices) n.copyWith(isRead: true)],
      pendingOps: {...state.pendingOps, _bulkKey},
      temporarilyVisibleIds: const <String>{},
    );
    _enqueue(() => _runBulkRead([for (final n in affected) n.id]));
  }

  Future<void> _runIndividualRead(String id) async {
    final markRead = _markRead;
    if (markRead == null || _disposed) return;
    final result = await markRead(id);
    if (_disposed) return;
    result.fold(
      onSuccess: (notice) {
        state = state.copyWith(
          notices: _upsert(state.notices, notice),
          pendingOps: _withoutPending(_readKey(id)),
          saveFailures: _withoutSaveFailure(
            (f) => !f.isBulk && f.noticeId == id,
          ),
        );
      },
      onFailure: (_) {
        state = state.copyWith(
          // Restore only if the optimistic flag is still present — never
          // clobber a newer committed value.
          notices: [
            for (final n in state.notices)
              n.id == id && n.isRead ? n.copyWith(isRead: false) : n,
          ],
          pendingOps: _withoutPending(_readKey(id)),
          saveFailures: [...state.saveFailures, SaveFailureInfo.individual(id)],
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

  /// Retries a failed save. [target] is the exact [SaveFailureInfo] the UI
  /// captured for its snackbar — it need not still be queued (the UI consumes
  /// entries when presenting them). Re-validates through the normal guards,
  /// so if state already moved on (e.g. a bulk read succeeded) it's a safe
  /// no-op. Falls back to the oldest queued failure when omitted.
  void retrySave([SaveFailureInfo? target]) {
    final failure = target ?? state.saveFailure;
    if (failure == null) return;
    state = state.copyWith(
      saveFailures: _withoutSaveFailure((f) => identical(f, failure)),
    );
    if (failure.isBulk) {
      markAllRead();
    } else if (failure.noticeId != null) {
      _startIndividualRead(failure.noticeId!);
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
