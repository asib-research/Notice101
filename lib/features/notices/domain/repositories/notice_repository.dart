import '../../../../core/errors/result.dart';
import '../entities/notice.dart';

abstract interface class NoticeRepository {
  Future<Result<List<Notice>>> fetchNotices({bool unreadOnly = false});

  Future<Result<Notice>> markNoticeRead(String id);

  Future<Result<Notice>> markNoticeUnread(String id);

  Future<Result<int>> markAllNoticesRead();
}
