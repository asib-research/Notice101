import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/notice.dart';
import 'notice_filter.dart';

part 'notices_state.freezed.dart';

/// Coarse load status. `error` is only used when no data has ever loaded;
/// refresh failures keep [NoticesStatus.ready] and surface via [loadFailure].
enum NoticesStatus { loading, refreshing, ready, error }

/// Retry context for a failed save operation. Consumed once by the UI layer
/// (snackbar) via `consumeSaveFailure` — never re-emitted by unrelated updates.
class SaveFailureInfo {
  const SaveFailureInfo.individual(this.noticeId) : isBulk = false;

  const SaveFailureInfo.bulk() : isBulk = true, noticeId = null;

  final bool isBulk;
  final String? noticeId;
}

/// Immutable UI state for the Notices screen. Holds the authoritative notice
/// collection plus interaction state; all list/count/visibility concerns are
/// derived getters — nothing is duplicated.
@freezed
abstract class NoticesUiState with _$NoticesUiState {
  const factory NoticesUiState({
    @Default(NoticesStatus.loading) NoticesStatus status,
    @Default(<Notice>[]) List<Notice> notices,
    Failure? loadFailure,
    @Default(false) bool hasLoaded,
    @Default(FilterAll()) NoticeFilter filter,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> temporarilyVisibleIds,
    @Default(<String>{}) Set<String> pendingOps,
    @Default(<SaveFailureInfo>[]) List<SaveFailureInfo> saveFailures,
  }) = _NoticesUiState;

  const NoticesUiState._();

  /// FIFO of unconsumed save failures — each entry stays associated with its
  /// own operation so Retry contexts can't be lost when ops fail back-to-back.
  /// The UI consumes entries one at a time via `consumeSaveFailure`.
  List<SaveFailureInfo> get saveFailureQueue => saveFailures;

  /// Oldest unconsumed failure (convenience for single-failure UIs/tests).
  SaveFailureInfo? get saveFailure =>
      saveFailures.isEmpty ? null : saveFailures.first;

  /// Authoritative unread count — derived, never stored separately.
  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Notices visible under the active filter. Under [FilterUnread], notices
  /// that were optimistically read while expanded remain visible via
  /// [temporarilyVisibleIds] until collapsed or the filter changes.
  List<Notice> get visibleNotices => switch (filter) {
    FilterAll() => notices,
    FilterUnread() => [
      for (final n in notices)
        if (!n.isRead || temporarilyVisibleIds.contains(n.id)) n,
    ],
  };

  /// True when the dataset itself is empty (distinct from caught-up).
  bool get isDatasetEmpty => hasLoaded && notices.isEmpty;

  /// Caught-up: Unread filter active, zero unread, and no temporarily
  /// retained expanded card.
  bool get isCaughtUp =>
      filter is FilterUnread &&
      unreadCount == 0 &&
      temporarilyVisibleIds.isEmpty;

  /// Whether a bulk save may be started.
  bool get canMarkAllRead =>
      hasLoaded && unreadCount > 0 && !pendingOps.contains('bulk');

  /// Whether [id] has any pending operation (individual or covered by bulk).
  bool isPending(String id) =>
      pendingOps.contains('read:$id') || pendingOps.contains('bulk');
}
