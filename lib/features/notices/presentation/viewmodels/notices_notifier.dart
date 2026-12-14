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

const _bulkKey = 'bulk';
String _opKey(String id) => 'op:$id';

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

  final Set<String> _uncertainIds = <String>{};

  final Map<String, int> _revisions = <String, int>{};

  int _revisionOf(String id) => _revisions[id] ?? 0;

  void _bumpRevision(String id) => _revisions[id] = _revisionOf(id) + 1;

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

          unawaited(Future<void>(_fetch));
        }
        return const NoticesUiState(status: NoticesStatus.loading);
      },
    );
  }

  Failure _asFailure(Object error) =>
      error is Failure ? error : UnknownFailure(message: error.toString());

  Future<void> _fetch({bool isRefresh = false}) async {
    if (_disposed || _fetchInFlight) return;
    final getNotices = _getNotices;
    if (getNotices == null) return;
    _fetchInFlight = true;
    final epoch = ++_fetchEpoch;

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
        state = state.copyWith(
          status: state.hasLoaded ? NoticesStatus.ready : NoticesStatus.error,
          hasLoaded: state.hasLoaded,
          loadFailure: failure,
        );
      },
    );

    if (_reconcilePending && !_disposed) {
      _reconcilePending = false;
      unawaited(_fetch(isRefresh: true));
    }
  }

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

  Future<void> refresh() => _fetch(isRefresh: true);

  void retryLoad() {
    if (state.loadFailure != null && _repo == null) {
      ref.invalidate(noticeRepositoryProvider);
      return;
    }
    unawaited(_fetch(isRefresh: state.hasLoaded));
  }

  void setFilter(NoticeFilter filter) {
    if (filter.runtimeType == state.filter.runtimeType) return;
    state = state.copyWith(
      filter: filter,

      temporarilyVisibleIds: filter is FilterUnread
          ? state.temporarilyVisibleIds
          : const <String>{},
    );
  }

  void setCategory(NoticeCategory? category) {
    if (category == state.selectedCategory) return;
    state = state.copyWith(selectedCategory: category);
  }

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

  void undoReadToggle(UndoInfo token) {
    final notice = _noticeById(token.noticeId);
    if (notice == null ||
        notice.isRead != token.expectedCurrent ||
        _revisionOf(token.noticeId) != token.revision) {
      return;
    }
    _startIndividualToggle(token.noticeId, token.restoreIsRead);
  }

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

        _uncertainIds.addAll(affectedIds);
        _reconcileAfterSaveFailure();
      },
    );
  }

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

  void consumeSaveFailure() {
    if (state.saveFailures.isNotEmpty) {
      state = state.copyWith(saveFailures: state.saveFailures.sublist(1));
    }
  }

  void consumeUndoToken() {
    if (state.undoTokens.isNotEmpty) {
      state = state.copyWith(undoTokens: state.undoTokens.sublist(1));
    }
  }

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

@riverpod
List<Notice> visibleNotices(Ref ref) =>
    ref.watch(noticesProvider).visibleNotices;

@riverpod
int unreadCount(Ref ref) => ref.watch(noticesProvider).unreadCount;
