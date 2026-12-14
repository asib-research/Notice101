import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/data/datasources/mock_http_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notices_api_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';
import 'package:notice_101/features/notices/data/notice_runtime.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory [ReadStateStore] double with failure injection and call counts.
class FakeReadStateStore implements ReadStateStore {
  final Set<String> ids = {};
  int saveCalls = 0;
  bool failWrites = false;
  bool failReads = false;

  @override
  Future<Result<Set<String>>> readReadIds() async {
    if (failReads) {
      return const FailureResult(StorageFailure(message: 'read fail'));
    }
    return Success(Set.of(ids));
  }

  @override
  Future<Result<void>> saveReadIds(Set<String> value) async {
    saveCalls++;
    if (failWrites) {
      return const FailureResult(StorageFailure(message: 'write fail'));
    }
    ids
      ..clear()
      ..addAll(value);
    return const Success(null);
  }
}

List<NoticeDto> _dataset() =>
    NoticesDataset.parse(File('assets/data/notices.json').readAsStringSync());

MockHttpAdapter _adapter({
  required FakeReadStateStore store,
  Set<String> initialReadIds = const {},
  Duration postDelay = Duration.zero,
}) {
  return MockHttpAdapter(
    notices: _dataset(),
    initialReadIds: initialReadIds,
    store: store,
    getDelay: Duration.zero,
    postDelay: postDelay,
  );
}

NoticeRepositoryImpl _repoFor(MockHttpAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'))
    ..httpClientAdapter = adapter;
  return NoticeRepositoryImpl(
    api: NoticesApiDataSource(dio: dio),
    mockAdapter: adapter,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loadNoticeBootstrap (hydration)', () {
    test('first launch: empty store yields dataset read flags only', () async {
      final store = FakeReadStateStore();
      final result = await loadNoticeBootstrap(
        store: store,
        datasetLoader: () async => _dataset(),
      );
      final boot = result.valueOrNull!;
      expect(boot.notices, hasLength(12));
      // Only dataset is_read ids are seeded by the adapter; persisted set is
      // empty here.
      expect(boot.readIds, isEmpty);
      final adapter = _adapter(store: store);
      expect(adapter.committedReadIds, hasLength(7)); // dataset read ids
    });

    test('hydrates persisted ids and drops obsolete ones', () async {
      final store = FakeReadStateStore()
        ..ids.addAll({'n_001', 'n_003', 'n_999', 'ghost'});
      final result = await loadNoticeBootstrap(
        store: store,
        datasetLoader: () async => _dataset(),
      );
      final boot = result.valueOrNull!;
      expect(boot.readIds, {'n_001', 'n_003'});
    });

    test('corrupted store surfaces ParseFailure, not silent empty', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesReadStateStore.storageKey: '{bad',
      });
      final prefs = await SharedPreferences.getInstance();
      final result = await loadNoticeBootstrap(
        store: SharedPreferencesReadStateStore(prefs),
        datasetLoader: () async => _dataset(),
      );
      expect(result.failureOrNull, isA<ParseFailure>());
    });

    test('store read failure propagates typed failure', () async {
      final store = FakeReadStateStore()..failReads = true;
      final result = await loadNoticeBootstrap(
        store: store,
        datasetLoader: () async => _dataset(),
      );
      expect(result.failureOrNull, isA<StorageFailure>());
    });

    test('invalid dataset fails bootstrap with ParseFailure', () async {
      final store = FakeReadStateStore();
      final bad = [
        NoticeDto(
          id: 'x',
          category: 'nope',
          titleEn: 't',
          titleBn: 't',
          bodyEn: 'b',
          bodyBn: 'b',
          publishedAt: '10:00:00',
          isRead: false,
        ),
      ];
      final result = await loadNoticeBootstrap(
        store: store,
        datasetLoader: () async => bad,
      );
      expect(result.failureOrNull, isA<ParseFailure>());
    });
  });

  group('durable saves', () {
    test('individual read persists before publishing', () async {
      final store = FakeReadStateStore();
      final repo = _repoFor(_adapter(store: store));
      final result = await repo.markNoticeRead('n_001');
      expect(result.valueOrNull!.isRead, isTrue);
      expect(store.ids, contains('n_001'));
      expect(store.saveCalls, 1);
    });

    test('bulk read persists the full read set in one write', () async {
      final store = FakeReadStateStore();
      final repo = _repoFor(_adapter(store: store));
      final result = await repo.markAllNoticesRead();
      expect(result.valueOrNull, 5);
      expect(store.saveCalls, 1);
      expect(store.ids, hasLength(12));
    });

    test('simulated restart: new adapter+repo sees committed state', () async {
      final store = FakeReadStateStore();
      final repo1 = _repoFor(_adapter(store: store));
      await repo1.markNoticeRead('n_001');
      await repo1.markAllNoticesRead();

      // "Restart": hydrate from the same store into a fresh adapter.
      final boot = (await loadNoticeBootstrap(
        store: store,
        datasetLoader: () async => _dataset(),
      )).valueOrNull!;
      final adapter2 = MockHttpAdapter(
        notices: boot.notices,
        persistedReadIds: boot.readIds,
        store: store,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final repo2 = _repoFor(adapter2);
      final all = await repo2.fetchNotices();
      expect(all.valueOrNull!.every((n) => n.isRead), isTrue);
      final unread = await repo2.fetchNotices(unreadOnly: true);
      expect(unread.valueOrNull, isEmpty);
    });

    test('API failure never writes persistence', () async {
      final store = FakeReadStateStore();
      final adapter = _adapter(store: store);
      adapter.debugControls.failNextSave = true;
      final repo = _repoFor(adapter);
      final result = await repo.markNoticeRead('n_001');
      expect(result.failureOrNull, isA<ServerFailure>());
      expect(store.saveCalls, 0);
      expect(store.ids, isEmpty);
      expect(adapter.committedReadIds, isNot(contains('n_001')));
    });

    test('storage failure fails the op and preserves memory state', () async {
      final store = FakeReadStateStore()..failWrites = true;
      final adapter = _adapter(store: store);
      final repo = _repoFor(adapter);
      final result = await repo.markNoticeRead('n_001');
      expect(result.failureOrNull, isA<StorageFailure>());
      // Memory must NOT contain the uncommitted flag.
      expect(adapter.committedReadIds, isNot(contains('n_001')));
      final check = await repo.fetchNotices(unreadOnly: true);
      expect(check.valueOrNull, hasLength(5));
    });

    test('concurrent individual saves lose no updates', () async {
      final store = FakeReadStateStore();
      final adapter = _adapter(store: store);
      final repo = _repoFor(adapter);
      final results = await Future.wait([
        repo.markNoticeRead('n_001'),
        repo.markNoticeRead('n_006'),
        repo.markNoticeRead('n_008'),
        repo.markNoticeRead('n_010'),
      ]);
      expect(results.every((r) => r.valueOrNull != null), isTrue);
      expect(store.ids, containsAll(['n_001', 'n_006', 'n_008', 'n_010']));
      expect(
        adapter.committedReadIds,
        containsAll(['n_001', 'n_006', 'n_008', 'n_010']),
      );
      // Final persisted set = 7 dataset-read + 4 newly read = 11
      // (n_003 remains unread).
      expect(store.ids, hasLength(11));
      expect(store.ids, isNot(contains('n_003')));
    });

    test('individual + bulk conflict resolves without lost updates', () async {
      final store = FakeReadStateStore();
      final adapter = _adapter(store: store);
      final repo = _repoFor(adapter);
      await Future.wait([
        repo.markNoticeRead('n_001'),
        repo.markAllNoticesRead(),
      ]);
      expect(store.ids, hasLength(12));
      expect(adapter.committedReadIds, hasLength(12));
    });

    test('cancellation during delay performs no persistence', () async {
      final store = FakeReadStateStore();
      final adapter = _adapter(
        store: store,
        postDelay: const Duration(milliseconds: 300),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'))
        ..httpClientAdapter = adapter;
      final cancel = CancelToken();
      final future = dio.post('/notices/n_001/read', cancelToken: cancel);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      cancel.cancel('test');
      await expectLater(future, throwsA(isA<DioException>()));
      expect(store.saveCalls, 0);
      expect(adapter.committedReadIds, isNot(contains('n_001')));
    });
  });

  group('real SharedPreferences integration', () {
    test('save → new store instance reads committed ids (restart)', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs1 = await SharedPreferences.getInstance();
      final store1 = SharedPreferencesReadStateStore(prefs1);
      final adapter = MockHttpAdapter(
        notices: _dataset(),
        store: store1,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final repo = _repoFor(adapter);
      await repo.markNoticeRead('n_001');
      await repo.markNoticeRead('n_006');

      // Simulate restart: a fresh store instance over the same backing prefs
      // reads what was committed (the mock plugin keeps its in-memory store).
      final store2 = SharedPreferencesReadStateStore(prefs1);
      final boot = (await loadNoticeBootstrap(
        store: store2,
        datasetLoader: () async => _dataset(),
      )).valueOrNull!;
      expect(boot.readIds, containsAll(['n_001', 'n_006']));
    });
  });
}
