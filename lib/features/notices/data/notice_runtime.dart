import '../../../core/errors/failures.dart';
import '../../../core/errors/result.dart';
import '../../../core/storage/read_state_store.dart';
import '../domain/entities/notice.dart';
import 'datasources/notices_dataset.dart';
import 'mappers/notice_mapper.dart';
import 'models/notice_dto.dart';

/// Everything the composition root needs to build the notices runtime:
/// the parsed dataset plus the reconciled persisted read ids.
class NoticeBootstrap {
  const NoticeBootstrap({required this.notices, required this.readIds});

  /// Parsed dataset DTOs (never mutated at runtime).
  final List<NoticeDto> notices;

  /// Persisted read ids intersected with valid dataset ids, or `null` when
  /// storage held no read state at all (first launch / cleared data). Pass
  /// as `persistedReadIds` when constructing the mock adapter — non-null is
  /// authoritative (empty set = everything unread); null falls back to the
  /// dataset `is_read` defaults.
  final Set<String>? readIds;
}

/// Startup hydration (LOCAL_STORAGE.md §2):
/// 1. Load + validate the bundled dataset.
/// 2. Load persisted read ids.
/// 3. Reconcile persisted ids against valid dataset ids (obsolete dropped).
/// 4. Return state for adapter seeding — the caller constructs
///    `MockHttpAdapter(persistedReadIds: bootstrap.readIds, store: store, ...)`.
///
/// Read flags already committed in storage are preserved across repeated
/// initialization; dataset `is_read` flags are applied by the adapter itself.
/// Storage/dataset failures return [FailureResult] — never silently treated
/// as an empty successful read.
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

  // Validate the whole dataset through the canonical mapper so a corrupt
  // asset fails at bootstrap rather than at first fetch.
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
