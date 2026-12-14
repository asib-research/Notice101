import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import 'notice_filter.dart';

part 'notices_state.freezed.dart';

/// Coarse load status. `error` is only used when no data has ever loaded;
/// refresh failures keep [NoticesStatus.ready] and surface via [loadFailure].
enum NoticesStatus { loading, refreshing, ready, error }

/// Retry context for a failed save operation. Consumed once by the UI layer
/// (snackbar) via `consumeSaveFailure` — never re-emitted by unrelated updates.
/// [targetIsRead] records the direction of an individual mutation (Phase 12
/// bidirectional read/unread); bulk ops are always read-direction.
class SaveFailureInfo {
  const SaveFailureInfo.individual(this.noticeId, {this.targetIsRead = true})
    : isBulk = false;

  const SaveFailureInfo.bulk()
    : isBulk = true,
      noticeId = null,
      targetIsRead = true;

  final bool isBulk;
  final String? noticeId;
  final bool targetIsRead;
}

/// Token captured when a swipe/button read-toggle is accepted. [restoreIsRead]
/// is the exact pre-gesture status; [expectedCurrent] is the status the
/// gesture produced; [revision] is the per-notice operation revision at
/// accept time. Undo is rejected as stale when the notice no longer holds
/// [expectedCurrent] OR its revision advanced — the revision guard closes
/// the ABA hole where read → unread → read would otherwise revalidate an
/// obsolete token merely because the flag matches again.
class UndoInfo {
  const UndoInfo({
    required this.noticeId,
    required this.restoreIsRead,
    required this.expectedCurrent,
    required this.revision,
  });

  final String noticeId;
  final bool restoreIsRead;
  final bool expectedCurrent;
  final int revision;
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

    /// BF01 category dimension — null means "All categories". Independent of
    /// [filter] (read-status); preserved across refresh/locale/theme.
    NoticeCategory? selectedCategory,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> temporarilyVisibleIds,
    @Default(<String>{}) Set<String> pendingOps,
    @Default(<SaveFailureInfo>[]) List<SaveFailureInfo> saveFailures,

    /// BF02 undo offers — one token per accepted swipe/button toggle, consumed
    /// once by the UI layer via `consumeUndoToken` (same FIFO pattern as
    /// [saveFailures]).
    @Default(<UndoInfo>[]) List<UndoInfo> undoTokens,
  }) = _NoticesUiState;

  const NoticesUiState._();

  /// FIFO of unconsumed save failures — each entry stays associated with its
  /// own operation so Retry contexts can't be lost when ops fail back-to-back.
  /// The UI consumes entries one at a time via `consumeSaveFailure`.
  List<SaveFailureInfo> get saveFailureQueue => saveFailures;

  /// Oldest unconsumed failure (convenience for single-failure UIs/tests).
  SaveFailureInfo? get saveFailure =>
      saveFailures.isEmpty ? null : saveFailures.first;

  /// Oldest unconsumed undo offer.
  UndoInfo? get undoToken => undoTokens.isEmpty ? null : undoTokens.first;

  /// Authoritative unread count — derived, never stored separately.
  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Notices visible under the active filters. Read-status filter applies
  /// first (with temporary expanded retention under Unread), then the
  /// optional category dimension (BF01).
  List<Notice> get visibleNotices {
    final byRead = switch (filter) {
      FilterAll() => notices,
      FilterUnread() => [
        for (final n in notices)
          if (!n.isRead || temporarilyVisibleIds.contains(n.id)) n,
      ],
    };
    final category = selectedCategory;
    if (category == null) return byRead;
    return [
      for (final n in byRead)
        if (n.category == category) n,
    ];
  }

  /// Whether the dataset contains at least one notice in [selectedCategory]
  /// (always true when no category is selected). Drives the category-empty
  /// state — distinct from dataset-empty and caught-up.
  bool get hasCategoryNotices =>
      selectedCategory == null ||
      notices.any((n) => n.category == selectedCategory);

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
      pendingOps.contains('op:$id') || pendingOps.contains('bulk');
}
