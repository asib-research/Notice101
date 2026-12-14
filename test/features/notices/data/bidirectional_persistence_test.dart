import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/data/datasources/mock_http_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';

import 'dart:io';

/// In-memory [ReadStateStore] for adapter-level persistence tests.
class _MemoryStore implements ReadStateStore {
  Set<String>? saved;
  int saveCalls = 0;

  @override
  Future<Result<Set<String>?>> readReadIds() async =>
      Success(saved == null ? null : Set.of(saved!));

  @override
  Future<Result<void>> saveReadIds(Set<String> ids) async {
    saveCalls++;
    saved = Set.of(ids);
    return const Success(null);
  }
}

Dio _dioFor(MockHttpAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<NoticeDto> dataset;

  setUpAll(() {
    dataset = NoticesDataset.parse(
      File('assets/data/notices.json').readAsStringSync(),
    );
  });

  group('BF02 bidirectional persistence', () {
    test(
      'unread endpoint removes a dataset-read notice and persists it',
      () async {
        final store = _MemoryStore();
        // n_002 is is_read:true in the dataset.
        final adapter = MockHttpAdapter(
          notices: dataset,
          store: store,
          getDelay: Duration.zero,
          postDelay: Duration.zero,
        );
        final dio = _dioFor(adapter);
        addTearDown(dio.close);

        final res = await dio.post<Map<String, Object?>>(
          '/notices/n_002/unread',
        );
        expect(res.statusCode, 200);
        expect(res.data!['is_read'], false);
        expect(adapter.committedReadIds, isNot(contains('n_002')));
        expect(store.saved, isNot(contains('n_002')));

        final list = await dio.get<Map<String, Object?>>('/notices');
        final n2 = (list.data!['notices'] as List)
            .map((e) => e as Map)
            .firstWhere((e) => e['id'] == 'n_002');
        expect(n2['is_read'], false);
      },
    );

    test('un-read survives restart via authoritative persisted seed', () async {
      final store = _MemoryStore();
      final adapter = MockHttpAdapter(
        notices: dataset,
        store: store,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio = _dioFor(adapter);
      addTearDown(dio.close);
      await dio.post<Map<String, Object?>>('/notices/n_002/unread');
      await dio.post<Map<String, Object?>>('/notices/n_004/unread');

      // "Restart": new adapter seeded ONLY from the persisted set.
      final adapter2 = MockHttpAdapter(
        notices: dataset,
        persistedReadIds: store.saved,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio2 = _dioFor(adapter2);
      addTearDown(dio2.close);
      expect(adapter2.committedReadIds, isNot(contains('n_002')));
      expect(adapter2.committedReadIds, isNot(contains('n_004')));
      // Untouched dataset reads are still read.
      expect(adapter2.committedReadIds, contains('n_005'));
      final list = await dio2.get<Map<String, Object?>>('/notices');
      final n2 = (list.data!['notices'] as List)
          .map((e) => e as Map)
          .firstWhere((e) => e['id'] == 'n_002');
      expect(n2['is_read'], false);
    });

    test('stored set omitting a dataset-read id keeps it unread', () async {
      // Proves bidirectional authority: the persisted set alone decides —
      // dataset is_read is NOT unioned back in.
      final adapter = MockHttpAdapter(
        notices: dataset,
        persistedReadIds: const {'n_002'},
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio = _dioFor(adapter);
      addTearDown(dio.close);
      expect(adapter.committedReadIds, {'n_002'});
    });

    test(
      'persisted empty set means everything unread (not dataset defaults)',
      () async {
        final adapter = MockHttpAdapter(
          notices: dataset,
          persistedReadIds: const {},
          getDelay: Duration.zero,
          postDelay: Duration.zero,
        );
        final dio = _dioFor(adapter);
        addTearDown(dio.close);
        expect(adapter.committedReadIds, isEmpty);
        final list = await dio.get<Map<String, Object?>>(
          '/notices',
          queryParameters: {'filter': 'unread'},
        );
        expect((list.data!['notices'] as List), hasLength(12));
      },
    );

    test('missing persisted state falls back to dataset is_read', () async {
      final adapter = MockHttpAdapter(
        notices: dataset,
        persistedReadIds: null,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      expect(adapter.committedReadIds, hasLength(7));
    });

    test('read→unread→read round-trips through the pipeline', () async {
      final store = _MemoryStore();
      final adapter = MockHttpAdapter(
        notices: dataset,
        store: store,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio = _dioFor(adapter);
      addTearDown(dio.close);
      await dio.post<Map<String, Object?>>('/notices/n_001/read');
      await dio.post<Map<String, Object?>>('/notices/n_001/unread');
      expect(adapter.committedReadIds, isNot(contains('n_001')));
      await dio.post<Map<String, Object?>>('/notices/n_001/read');
      expect(adapter.committedReadIds, contains('n_001'));
      expect(store.saved, contains('n_001'));
    });

    test('unread on unknown id → 404; invalid route still 404', () async {
      final adapter = MockHttpAdapter(
        notices: dataset,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio = _dioFor(adapter);
      addTearDown(dio.close);
      await expectLater(
        dio.post<Map<String, Object?>>('/notices/n_999/unread'),
        throwsA(isA<DioException>()),
      );
      await expectLater(
        dio.post<Map<String, Object?>>('/notices/n_001/unread/extra'),
        throwsA(isA<DioException>()),
      );
    });

    test('concurrent read and unread on different ids both apply', () async {
      final adapter = MockHttpAdapter(
        notices: dataset,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      );
      final dio = _dioFor(adapter);
      addTearDown(dio.close);
      await Future.wait([
        dio.post<Map<String, Object?>>('/notices/n_001/read'),
        dio.post<Map<String, Object?>>('/notices/n_002/unread'),
        dio.post<Map<String, Object?>>('/notices/n_003/read'),
      ]);
      expect(adapter.committedReadIds, contains('n_001'));
      expect(adapter.committedReadIds, isNot(contains('n_002')));
      expect(adapter.committedReadIds, contains('n_003'));
    });
  });
}
