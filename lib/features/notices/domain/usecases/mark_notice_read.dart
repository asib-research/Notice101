import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

/// Marks one notice read. Rejects empty identifiers before hitting the
/// repository; idempotent semantics are enforced by the repository contract.
class MarkNoticeRead {
  const MarkNoticeRead(this._repository);

  final NoticeRepository _repository;

  Future<Result<Notice>> call(String id) {
    if (id.isEmpty) {
      return Future.value(
        const FailureResult(ValidationFailure(message: 'empty notice id')),
      );
    }
    return _repository.markNoticeRead(id);
  }
}
