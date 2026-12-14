import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import 'notice_filter.dart';

part 'notices_state.freezed.dart';

enum NoticesStatus { loading, refreshing, ready, error }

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

@freezed
abstract class NoticesUiState with _$NoticesUiState {
  const factory NoticesUiState({
    @Default(NoticesStatus.loading) NoticesStatus status,
    @Default(<Notice>[]) List<Notice> notices,
    Failure? loadFailure,
    @Default(false) bool hasLoaded,
    @Default(FilterAll()) NoticeFilter filter,

    NoticeCategory? selectedCategory,
    @Default(<String>{}) Set<String> expandedIds,
    @Default(<String>{}) Set<String> temporarilyVisibleIds,
    @Default(<String>{}) Set<String> pendingOps,
    @Default(<SaveFailureInfo>[]) List<SaveFailureInfo> saveFailures,

    @Default(<UndoInfo>[]) List<UndoInfo> undoTokens,
  }) = _NoticesUiState;

  const NoticesUiState._();

  List<SaveFailureInfo> get saveFailureQueue => saveFailures;

  SaveFailureInfo? get saveFailure =>
      saveFailures.isEmpty ? null : saveFailures.first;

  UndoInfo? get undoToken => undoTokens.isEmpty ? null : undoTokens.first;

  int get unreadCount => notices.where((n) => !n.isRead).length;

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

  bool get hasCategoryNotices =>
      selectedCategory == null ||
      notices.any((n) => n.category == selectedCategory);

  bool get isDatasetEmpty => hasLoaded && notices.isEmpty;

  bool get isCaughtUp =>
      filter is FilterUnread &&
      unreadCount == 0 &&
      temporarilyVisibleIds.isEmpty;

  bool get canMarkAllRead =>
      hasLoaded && unreadCount > 0 && !pendingOps.contains('bulk');

  bool isPending(String id) =>
      pendingOps.contains('op:$id') || pendingOps.contains('bulk');
}
