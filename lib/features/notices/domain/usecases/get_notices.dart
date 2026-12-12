import '../../../../core/errors/result.dart';
import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

/// Fetches the notice list, optionally restricted to unread items.
class GetNotices {
  const GetNotices(this._repository);

  final NoticeRepository _repository;

  Future<Result<List<Notice>>> call({bool unreadOnly = false}) {
    return _repository.fetchNotices(unreadOnly: unreadOnly);
  }
}
