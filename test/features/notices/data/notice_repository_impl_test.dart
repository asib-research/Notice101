import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/features/notices/data/datasources/mock_http_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notices_api_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

NoticeRepositoryImpl _repoFor(MockHttpAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'))
    ..httpClientAdapter = adapter;
  return NoticeRepositoryImpl(
    api: NoticesApiDataSource(dio: dio),
    mockAdapter: adapter,
  );
}

MockHttpAdapter _adapter({List<NoticeDto>? notices, bool online = true}) {
  return MockHttpAdapter(
    notices:
        notices ??
        NoticesDataset.parse(
          File('assets/data/notices.json').readAsStringSync(),
        ),
    getDelay: Duration.zero,
    postDelay: Duration.zero,
    isOnline: () => online,
  );
}

void main() {
  group('fetchNotices', () {
    test('returns 12 mapped domain notices in asset order', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.fetchNotices();
      final notices = result.valueOrNull!;
      expect(notices, hasLength(12));
      expect(notices.first.id, 'n_001');
      expect(notices.first.category, NoticeCategory.classes);
      expect(notices.first.titleBn, isNotEmpty);
      expect(notices.first.isRead, isFalse);
      expect(notices.last.id, 'n_012');
    });

    test('unreadOnly returns only unread notices', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.fetchNotices(unreadOnly: true);
      final notices = result.valueOrNull!;
      expect(notices, hasLength(5));
      expect(notices.every((n) => !n.isRead), isTrue);
    });

    test('offline maps to NetworkFailure', () async {
      final repo = _repoFor(_adapter(online: false));
      final result = await repo.fetchNotices();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('malformed category maps to ParseFailure', () async {
      final bad = [
        NoticeDto(
          id: 'x_1',
          category: 'bogus',
          titleEn: 'T',
          titleBn: 'T',
          bodyEn: 'B',
          bodyBn: 'B',
          publishedAt: '10:00:00',
          isRead: false,
        ),
      ];
      final repo = _repoFor(_adapter(notices: bad));
      final result = await repo.fetchNotices();
      expect(result.failureOrNull, isA<ParseFailure>());
    });

    test('invalid timestamp maps to ParseFailure', () async {
      final bad = [
        NoticeDto(
          id: 'x_1',
          category: 'general',
          titleEn: 'T',
          titleBn: 'T',
          bodyEn: 'B',
          bodyBn: 'B',
          publishedAt: '25:99:99',
          isRead: false,
        ),
      ];
      final repo = _repoFor(_adapter(notices: bad));
      final result = await repo.fetchNotices();
      expect(result.failureOrNull, isA<ParseFailure>());
    });

    test('duplicate ids map to ParseFailure', () async {
      NoticeDto make() => NoticeDto(
        id: 'dup',
        category: 'general',
        titleEn: 'T',
        titleBn: 'T',
        bodyEn: 'B',
        bodyBn: 'B',
        publishedAt: '10:00:00',
        isRead: false,
      );
      final repo = _repoFor(_adapter(notices: [make(), make()]));
      final result = await repo.fetchNotices();
      expect(result.failureOrNull, isA<ParseFailure>());
    });

    test('empty dataset returns empty list', () async {
      final adapter = _adapter(notices: const []);
      adapter.debugControls.emptyResponse = false;
      final repo = _repoFor(adapter);
      final result = await repo.fetchNotices();
      expect(result.valueOrNull, isEmpty);
    });
  });

  group('markNoticeRead', () {
    test('returns updated domain Notice with isRead true', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.markNoticeRead('n_001');
      final notice = result.valueOrNull!;
      expect(notice.id, 'n_001');
      expect(notice.isRead, isTrue);
      expect(notice.titleEn, 'Class rescheduled');
    });

    test('unknown id maps to ServerFailure', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.markNoticeRead('n_999');
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('offline maps to NetworkFailure and preserves read state', () async {
      var online = true;
      final adapter = MockHttpAdapter(
        notices: NoticesDataset.parse(
          File('assets/data/notices.json').readAsStringSync(),
        ),
        getDelay: Duration.zero,
        postDelay: Duration.zero,
        isOnline: () => online,
      );
      final repo = _repoFor(adapter);
      online = false;
      final result = await repo.markNoticeRead('n_001');
      expect(result.failureOrNull, isA<NetworkFailure>());
      online = true;
      final check = await repo.fetchNotices(unreadOnly: true);
      expect(check.valueOrNull, hasLength(5)); // n_001 still unread
    });
  });

  group('markNoticeUnread', () {
    test('returns updated domain Notice with isRead false', () async {
      final repo = _repoFor(_adapter());
      // n_002 is read in the dataset.
      final result = await repo.markNoticeUnread('n_002');
      final notice = result.valueOrNull!;
      expect(notice.id, 'n_002');
      expect(notice.isRead, isFalse);
      expect(notice.attachment, isNull);
    });

    test('unknown id maps to ServerFailure', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.markNoticeUnread('n_999');
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('unread survives repository-level refetch', () async {
      final repo = _repoFor(_adapter());
      await repo.markNoticeUnread('n_002');
      final all = await repo.fetchNotices();
      expect(
        all.valueOrNull!.firstWhere((n) => n.id == 'n_002').isRead,
        isFalse,
      );
    });
  });

  group('markAllNoticesRead', () {
    test('returns updated count and subsequent fetch shows all read', () async {
      final repo = _repoFor(_adapter());
      final result = await repo.markAllNoticesRead();
      expect(result.valueOrNull, 5);
      final all = await repo.fetchNotices();
      expect(all.valueOrNull!.every((n) => n.isRead), isTrue);
    });

    test('offline maps to NetworkFailure', () async {
      final repo = _repoFor(_adapter(online: false));
      final result = await repo.markAllNoticesRead();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });
}
