import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/usecases/get_notices.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_all_notices_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_read.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_unread.dart';

Notice buildNotice({
  String id = 'n_001',
  NoticeCategory category = NoticeCategory.classes,
  bool isRead = false,
}) {
  return Notice(
    id: id,
    category: category,
    titleEn: 'Title EN',
    titleBn: 'শিরোনাম',
    bodyEn: 'Body EN',
    bodyBn: 'বিষয়বস্তু',
    publishedAt: '09:45:00',
    isRead: isRead,
  );
}

class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository({this.notices = const [], this.failure});

  List<Notice> notices;
  final Failure? failure;
  String? lastMarkedId;
  bool markAllCalled = false;
  bool? lastUnreadOnly;

  @override
  Future<Result<List<Notice>>> fetchNotices({bool unreadOnly = false}) async {
    lastUnreadOnly = unreadOnly;
    if (failure != null) return FailureResult(failure!);
    return Success(
      unreadOnly ? notices.where((n) => !n.isRead).toList() : notices,
    );
  }

  @override
  Future<Result<Notice>> markNoticeRead(String id) async {
    lastMarkedId = id;
    if (failure != null) return FailureResult(failure!);
    final index = notices.indexWhere((n) => n.id == id);
    if (index == -1) {
      return const FailureResult(ServerFailure(message: 'not found'));
    }
    notices[index] = notices[index].copyWith(isRead: true);
    return Success(notices[index]);
  }

  @override
  Future<Result<Notice>> markNoticeUnread(String id) async {
    if (failure != null) return FailureResult(failure!);
    final index = notices.indexWhere((n) => n.id == id);
    if (index == -1) {
      return const FailureResult(ServerFailure(message: 'not found'));
    }
    notices[index] = notices[index].copyWith(isRead: false);
    return Success(notices[index]);
  }

  @override
  Future<Result<int>> markAllNoticesRead() async {
    markAllCalled = true;
    if (failure != null) return FailureResult(failure!);
    final unread = notices.where((n) => !n.isRead).length;
    notices = notices.map((n) => n.copyWith(isRead: true)).toList();
    return Success(unread);
  }
}

void main() {
  group('Notice entity', () {
    test('copyWith toggles only isRead and preserves other fields', () {
      final notice = buildNotice();
      final read = notice.copyWith(isRead: true);

      expect(read.isRead, isTrue);
      expect(read.id, notice.id);
      expect(read.titleBn, notice.titleBn);
      expect(read, isNot(same(notice)));
      expect(notice.isRead, isFalse, reason: 'original must stay unchanged');
    });

    test('equality covers all fields', () {
      expect(buildNotice(), buildNotice());
      expect(buildNotice(isRead: true), isNot(buildNotice()));
      expect(buildNotice(id: 'n_002'), isNot(buildNotice()));
      expect(buildNotice().hashCode, buildNotice().hashCode);
    });

    test('empty id is guarded by use case, not entity asserts', () async {
      // Entity has no asserts (const constructor); MarkNoticeRead validates.
      final repo = FakeNoticeRepository(notices: [buildNotice()]);
      final result = await MarkNoticeRead(repo)('');
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('NoticeCategory', () {
    test('exposes stable lowercase ids', () {
      expect(NoticeCategory.classes.id, 'classes');
      expect(NoticeCategory.exams.id, 'exams');
      expect(NoticeCategory.general.id, 'general');
    });
  });

  group('GetNotices', () {
    test('returns all notices by default', () async {
      final repo = FakeNoticeRepository(
        notices: [
          buildNotice(),
          buildNotice(id: 'n_002', isRead: true),
        ],
      );
      final result = await GetNotices(repo)();

      expect(result.valueOrNull, hasLength(2));
      expect(repo.lastUnreadOnly, isFalse);
    });

    test('passes unreadOnly through to repository', () async {
      final repo = FakeNoticeRepository(
        notices: [
          buildNotice(),
          buildNotice(id: 'n_002', isRead: true),
        ],
      );
      final result = await GetNotices(repo)(unreadOnly: true);

      expect(repo.lastUnreadOnly, isTrue);
      expect(result.valueOrNull, hasLength(1));
    });

    test('propagates typed failure', () async {
      final repo = FakeNoticeRepository(failure: const NetworkFailure());
      final result = await GetNotices(repo)();

      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('MarkNoticeRead', () {
    test('marks notice read via repository', () async {
      final repo = FakeNoticeRepository(notices: [buildNotice()]);
      final result = await MarkNoticeRead(repo)('n_001');

      expect(result.valueOrNull?.isRead, isTrue);
      expect(repo.lastMarkedId, 'n_001');
    });

    test('rejects empty id without calling repository', () async {
      final repo = FakeNoticeRepository(notices: [buildNotice()]);
      final result = await MarkNoticeRead(repo)('');

      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(repo.lastMarkedId, isNull);
    });

    test('propagates repository failure', () async {
      final repo = FakeNoticeRepository(failure: const ServerFailure());
      final result = await MarkNoticeRead(repo)('n_001');

      expect(result.failureOrNull, isA<ServerFailure>());
    });
  });

  group('MarkNoticeUnread', () {
    test('marks notice unread via repository', () async {
      final repo = FakeNoticeRepository(notices: [buildNotice(isRead: true)]);
      final result = await MarkNoticeUnread(repo)('n_001');

      expect(result.valueOrNull?.isRead, isFalse);
      expect(repo.notices.single.isRead, isFalse);
    });

    test('rejects empty id without calling repository', () async {
      final repo = FakeNoticeRepository(notices: [buildNotice(isRead: true)]);
      final result = await MarkNoticeUnread(repo)('');

      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(repo.notices.single.isRead, isTrue);
    });

    test('propagates repository failure', () async {
      final repo = FakeNoticeRepository(
        notices: [buildNotice(isRead: true)],
        failure: const ServerFailure(),
      );
      final result = await MarkNoticeUnread(repo)('n_001');

      expect(result.failureOrNull, isA<ServerFailure>());
      expect(repo.notices.single.isRead, isTrue);
    });
  });

  group('MarkAllNoticesRead', () {
    test('returns updated count', () async {
      final repo = FakeNoticeRepository(
        notices: [
          buildNotice(),
          buildNotice(id: 'n_002', isRead: true),
        ],
      );
      final result = await MarkAllNoticesRead(repo)();

      expect(result.valueOrNull, 1);
      expect(repo.markAllCalled, isTrue);
      expect(repo.notices.every((n) => n.isRead), isTrue);
    });

    test('propagates failure without mutating', () async {
      final repo = FakeNoticeRepository(
        notices: [buildNotice()],
        failure: const NetworkFailure(),
      );
      final result = await MarkAllNoticesRead(repo)();

      expect(result.failureOrNull, isA<NetworkFailure>());
      expect(repo.notices.single.isRead, isFalse);
    });
  });

  group('Phase 14 coverage helpers', () {
    test('NoticeAttachment equality and hashCode', () {
      const a = NoticeAttachment(name: 'a.pdf', type: 'pdf', url: 'https://x');
      const b = NoticeAttachment(name: 'a.pdf', type: 'pdf', url: 'https://x');
      const c = NoticeAttachment(name: 'b.pdf', type: 'pdf', url: 'https://x');
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
      expect(a.toString(), contains('NoticeAttachment'));
    });

    test('Result helpers: valueOrNull/failureOrNull on both variants', () {
      const ok = Success<int>(42);
      const bad = FailureResult<int>(NetworkFailure());
      expect(ok.valueOrNull, 42);
      expect(ok.failureOrNull, isNull);
      expect(bad.valueOrNull, isNull);
      expect(bad.failureOrNull, isA<NetworkFailure>());
    });

    test('Failure.isRetryable: only ParseFailure is non-retryable', () {
      expect(const NetworkFailure().isRetryable, isTrue);
      expect(const ServerFailure().isRetryable, isTrue);
      expect(const StorageFailure().isRetryable, isTrue);
      expect(const ValidationFailure().isRetryable, isTrue);
      expect(const UnknownFailure().isRetryable, isTrue);
      expect(const ParseFailure().isRetryable, isFalse);
    });
  });
}
