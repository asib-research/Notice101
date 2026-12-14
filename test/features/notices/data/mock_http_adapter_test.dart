import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/mock_http_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';

Dio _dioFor(MockHttpAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'));
  dio.httpClientAdapter = adapter;
  return dio;
}

void main() {
  late List<NoticeDto> dataset;
  late MockHttpAdapter adapter;
  late Dio dio;

  setUpAll(() {
    dataset = NoticesDataset.parse(
      File('assets/data/notices.json').readAsStringSync(),
    );
  });

  setUp(() {
    adapter = MockHttpAdapter(
      notices: dataset,
      getDelay: Duration.zero,
      postDelay: Duration.zero,
    );
    dio = _dioFor(adapter);
  });

  tearDown(() => dio.close());

  group('GET /notices', () {
    test('returns all 12 notices with server_time', () async {
      final res = await dio.get<Map<String, Object?>>('/notices');
      expect(res.statusCode, 200);
      final body = res.data!;
      expect(body['server_time'], isA<String>());
      expect((body['notices'] as List), hasLength(12));
      final first = (body['notices'] as List).first as Map;
      expect(first['id'], 'n_001');
      expect(first['title_en'], 'Class rescheduled');
      expect(first['title_bn'], isNotEmpty);
      expect(first['is_read'], false);
    });

    test('?filter=unread returns only unread notices', () async {
      final res = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      final notices = res.data!['notices'] as List;
      expect(notices, hasLength(5));
      for (final n in notices) {
        expect((n as Map)['is_read'], false);
      }
    });

    test('unknown filter value is ignored (returns all)', () async {
      final res = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'bogus'},
      );
      expect((res.data!['notices'] as List), hasLength(12));
    });
  });

  group('POST /notices/{id}/read', () {
    test('marks a notice read and subsequent GET reflects it', () async {
      final before = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      expect((before.data!['notices'] as List), hasLength(5));

      final post = await dio.post<Map<String, Object?>>('/notices/n_001/read');
      expect(post.data, {'id': 'n_001', 'is_read': true});

      final after = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      final unread = after.data!['notices'] as List;
      expect(unread, hasLength(4));
      expect(unread.any((n) => (n as Map)['id'] == 'n_001'), isFalse);
    });

    test('is idempotent — marking twice succeeds', () async {
      await dio.post('/notices/n_001/read');
      final second = await dio.post<Map<String, Object?>>(
        '/notices/n_001/read',
      );
      expect(second.data, {'id': 'n_001', 'is_read': true});
    });

    test('unknown id returns 404', () async {
      await expectLater(
        dio.post('/notices/n_999/read'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });
  });

  group('POST /notices/read-all', () {
    test('marks everything read and reports updated count', () async {
      final res = await dio.post<Map<String, Object?>>('/notices/read-all');
      expect(res.data, {'updated': 5});

      final unread = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      expect((unread.data!['notices'] as List), isEmpty);

      // Second call updates nothing.
      final again = await dio.post<Map<String, Object?>>('/notices/read-all');
      expect(again.data, {'updated': 0});
    });
  });

  group('routing & errors', () {
    test('unknown path returns 404', () async {
      await expectLater(
        dio.get('/nope'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('unsupported method returns 404', () async {
      await expectLater(dio.put('/notices'), throwsA(isA<DioException>()));
    });

    test('bundled dataset is never mutated by requests', () async {
      await dio.post('/notices/n_001/read');
      await dio.post('/notices/read-all');
      expect(dataset.first.isRead, isFalse); // DTO still original
      expect(adapter.noticeById('n_001')?.isRead, isTrue); // state updated
    });
  });

  group('delays', () {
    test('GET honors injected getDelay', () async {
      final slow = MockHttpAdapter(
        notices: dataset,
        getDelay: const Duration(milliseconds: 60),
        postDelay: Duration.zero,
      );
      final d = _dioFor(slow);
      addTearDown(d.close);
      final sw = Stopwatch()..start();
      await d.get('/notices');
      sw.stop();
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(55));
    });

    test('POST honors injected postDelay', () async {
      final slow = MockHttpAdapter(
        notices: dataset,
        getDelay: Duration.zero,
        postDelay: const Duration(milliseconds: 60),
      );
      final d = _dioFor(slow);
      addTearDown(d.close);
      final sw = Stopwatch()..start();
      await d.post('/notices/n_001/read');
      sw.stop();
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(55));
    });
  });

  group('debug controls', () {
    test('failNextLoad fails once then recovers', () async {
      adapter.debugControls.failNextLoad = true;
      await expectLater(dio.get('/notices'), throwsA(isA<DioException>()));
      // Consumed — next load succeeds.
      final res = await dio.get<Map<String, Object?>>('/notices');
      expect((res.data!['notices'] as List), hasLength(12));
    });

    test('failNextSave fails once then recovers and preserves state', () async {
      adapter.debugControls.failNextSave = true;
      await expectLater(
        dio.post('/notices/n_001/read'),
        throwsA(isA<DioException>()),
      );
      // Read flag must NOT have been mutated by the failed save.
      final unread = await dio.get<Map<String, Object?>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      expect((unread.data!['notices'] as List), hasLength(5));

      final ok = await dio.post<Map<String, Object?>>('/notices/n_001/read');
      expect(ok.data, {'id': 'n_001', 'is_read': true});
    });

    test('emptyResponse returns empty list until toggled off', () async {
      adapter.debugControls.emptyResponse = true;
      final res = await dio.get<Map<String, Object?>>('/notices');
      expect((res.data!['notices'] as List), isEmpty);
      adapter.debugControls.emptyResponse = false;
      final res2 = await dio.get<Map<String, Object?>>('/notices');
      expect((res2.data!['notices'] as List), hasLength(12));
    });
  });

  group('connectivity', () {
    test('offline throws connectionError and does not mutate state', () async {
      var online = false;
      final off = MockHttpAdapter(
        notices: dataset,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
        isOnline: () => online,
      );
      final d = _dioFor(off);
      addTearDown(d.close);

      await expectLater(
        d.get('/notices'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
      await expectLater(
        d.post('/notices/n_001/read'),
        throwsA(isA<DioException>()),
      );

      // Recovery after connectivity restoration.
      online = true;
      final res = await d.get<Map<String, Object?>>('/notices');
      expect((res.data!['notices'] as List), hasLength(12));
    });

    test('async isOnline probe is awaited before the first request', () async {
      // Simulates connectivity_plus initial detection: the probe resolves
      // asynchronously and must gate the request (offline-start race fix).
      final gate = Completer<bool>();
      final adapter = MockHttpAdapter(
        notices: dataset,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
        isOnline: () => gate.future,
      );
      final d = _dioFor(adapter);
      addTearDown(d.close);

      var responded = false;
      final pending = d.get('/notices').then((_) => responded = true);
      await pumpEventQueue();
      expect(responded, isFalse); // request blocked on connectivity probe

      gate.complete(false);
      await expectLater(
        pending,
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
    });
  });
}
