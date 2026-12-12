import '../../../../core/errors/result.dart';
import '../repositories/notice_repository.dart';

/// Marks every notice read. Returns the count of updated notices.
class MarkAllNoticesRead {
  const MarkAllNoticesRead(this._repository);

  final NoticeRepository _repository;

  Future<Result<int>> call() => _repository.markAllNoticesRead();
}
