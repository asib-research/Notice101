import 'dart:async';

import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Test notice factory.
Notice fakeNotice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'T$id',
  titleBn: 'T$id',
  bodyEn: 'B$id',
  bodyBn: 'B$id',
  publishedAt: '10:00:00',
  isRead: isRead,
);

/// Scriptable domain-contract double. Handlers give tests full control over
/// timing and results; counters verify duplicate-request prevention.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository([List<Notice>? notices])
    : _notices = List.of(
        notices ??
            [fakeNotice('a'), fakeNotice('b', isRead: true), fakeNotice('c')],
      );

  List<Notice> _notices;
  int fetchCalls = 0;
  int markReadCalls = 0;
  int markAllCalls = 0;

  Future<Result<List<Notice>>> Function(bool unreadOnly)? fetchHandler;
  Future<Result<Notice>> Function(String id)? readHandler;
  Future<Result<int>> Function()? bulkHandler;

  @override
  Future<Result<List<Notice>>> fetchNotices({bool unreadOnly = false}) {
    fetchCalls++;
    final h = fetchHandler;
    if (h != null) return h(unreadOnly);
    final list = unreadOnly
        ? _notices.where((n) => !n.isRead).toList()
        : List<Notice>.of(_notices);
    return Future.value(Success(list));
  }

  @override
  Future<Result<Notice>> markNoticeRead(String id) {
    markReadCalls++;
    final h = readHandler;
    if (h != null) return h(id);
    _notices = [
      for (final n in _notices) n.id == id ? n.copyWith(isRead: true) : n,
    ];
    return Future.value(Success(_notices.firstWhere((n) => n.id == id)));
  }

  @override
  Future<Result<int>> markAllNoticesRead() {
    markAllCalls++;
    final h = bulkHandler;
    if (h != null) return h();
    final updated = _notices.where((n) => !n.isRead).length;
    _notices = [for (final n in _notices) n.copyWith(isRead: true)];
    return Future.value(Success(updated));
  }
}
