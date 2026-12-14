import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/storage/read_state_store.dart';
import '../domain/entities/notice.dart';
import 'datasources/notices_dataset.dart';
import 'mappers/notice_mapper.dart';
import 'models/notice_dto.dart';

class NoticeBootstrap {
  const NoticeBootstrap({required this.notices, required this.readIds});

  final List<NoticeDto> notices;

  final Set<String>? readIds;
}

Future<Result<NoticeBootstrap>> loadNoticeBootstrap({
  required ReadStateStore store,
  Future<List<NoticeDto>> Function()? datasetLoader,
}) async {
  final List<NoticeDto> dtos;
  try {
    dtos = await (datasetLoader ?? NoticesDataset.load)();
  } on FormatException catch (e) {
    return FailureResult(ParseFailure(message: e.message));
  } catch (e) {
    return FailureResult(UnknownFailure(message: e.toString()));
  }

  final List<Notice> entities;
  try {
    entities = NoticeMapper.toDomainList(dtos);
  } on FormatException catch (e) {
    return FailureResult(ParseFailure(message: e.message));
  }

  final stored = await store.readReadIds();
  return stored.fold(
    onSuccess: (ids) {
      final validIds = {for (final n in entities) n.id};
      return Success(
        NoticeBootstrap(
          notices: dtos,
          readIds: ids?.where(validIds.contains).toSet(),
        ),
      );
    },
    onFailure: (f) => FailureResult<NoticeBootstrap>(f),
  );
}
