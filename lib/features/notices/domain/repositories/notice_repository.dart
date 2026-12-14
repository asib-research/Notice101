import '../../../../core/errors/result.dart';
import '../entities/notice.dart';

/// Domain contract for notice operations. Implemented by the data layer;
/// consumed by use cases. No transport, DTO, or storage types cross this
/// boundary.
abstract interface class NoticeRepository {
  /// Fetches notices. When [unreadOnly] is true only unread notices are
  /// returned (mirrors `GET /notices?filter=unread`).
  Future<Result<List<Notice>>> fetchNotices({bool unreadOnly = false});

  /// Marks a single notice read. Must be idempotent — marking an already-read
  /// notice is a successful no-op.
  Future<Result<Notice>> markNoticeRead(String id);

  /// Marks a single notice unread (Phase 12 BF02). Idempotent — marking an
  /// already-unread notice is a successful no-op. Backed by the bonus
  /// `POST /notices/{id}/unread` mock endpoint.
  Future<Result<Notice>> markNoticeUnread(String id);

  /// Marks every notice read. Returns the number of notices updated.
  Future<Result<int>> markAllNoticesRead();
}
