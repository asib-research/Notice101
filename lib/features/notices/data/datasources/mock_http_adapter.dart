import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/debug/mock_debug_controls.dart';
import '../../../../core/storage/read_state_store.dart';
import '../models/notice_dto.dart';

/// In-process Dio [HttpClientAdapter] that answers the four Notice 101 mock
/// endpoints. No network is ever touched.
///
/// - Authoritative read state lives in [_readIds]. When [persistedReadIds]
///   is provided it is the COMPLETE effective read set (Phase 12 BF02 —
///   bidirectional read/unread, so absence means unread); otherwise the set
///   is seeded from the dataset's own `is_read` flags plus [initialReadIds]
///   (additive test/hydration seam, Phase 08).
/// - When a [ReadStateStore] is injected, every successful POST first persists
///   the candidate read-id set, then publishes it to memory — a storage
///   failure produces an HTTP 500 `storage_failure` and leaves memory
///   unchanged. Mutations are serialized through [_mutationQueue] so
///   concurrent saves cannot lose updates.
/// - The bundled JSON asset is never mutated: notices are held as immutable
///   DTOs and read state is tracked separately, then merged at serialization.
/// - Ordering per request: connectivity check → route resolution (404) →
///   one-shot failure flags → injected delay → response.
class MockHttpAdapter implements HttpClientAdapter {
  MockHttpAdapter({
    required List<NoticeDto> notices,
    Set<String> initialReadIds = const {},
    Set<String>? persistedReadIds,
    ReadStateStore? store,
    this.getDelay = const Duration(seconds: 5),
    this.postDelay = const Duration(milliseconds: 500),
    DateTime Function()? clock,
    FutureOr<bool> Function()? isOnline,
    MockDebugControls? debugControls,
  }) : _notices = List.unmodifiable(notices),
       _readIds = persistedReadIds != null
           ? <String>{...persistedReadIds}
           : <String>{
               for (final n in notices)
                 if (n.isRead) n.id,
               ...initialReadIds,
             },
       _persistedSeed = persistedReadIds != null,
       // ignore: prefer_initializing_formals
       _store = store,
       _clock = clock ?? DateTime.now,
       _isOnline = isOnline ?? (() => true),
       debugControls = debugControls ?? MockDebugControls();

  static const _basePath = '/notices';

  final List<NoticeDto> _notices;
  final Set<String> _readIds;
  final bool _persistedSeed;
  final ReadStateStore? _store;
  Future<void> _mutationQueue = Future<void>.value();
  final DateTime Function() _clock;
  final FutureOr<bool> Function() _isOnline;

  /// GET delay (default 5s — makes the loading state visible).
  final Duration getDelay;

  /// POST delay (default 500ms).
  final Duration postDelay;

  /// Deterministic failure/empty controls (see [MockDebugControls]).
  final MockDebugControls debugControls;

  /// Currently committed read ids (unmodifiable view) — for tests and
  /// hydration verification.
  Set<String> get committedReadIds => Set.unmodifiable(_readIds);

  /// Test/inspection hook: whether the adapter was seeded from an
  /// authoritative persisted set (vs dataset defaults).
  bool get hasPersistedSeed => _persistedSeed;

  /// Looks up a notice with its *current* effective read state. Used by the
  /// repository to resolve the domain entity after a successful POST without
  /// an extra GET. Returns null for unknown ids.
  NoticeDto? noticeById(String id) {
    for (final dto in _notices) {
      if (dto.id == id) {
        return NoticeDto.fromJson({
          ...dto.toJson(),
          'is_read': _readIds.contains(id),
        });
      }
    }
    return null;
  }

  bool _isRead(NoticeDto dto) => _readIds.contains(dto.id);

  Map<String, Object?> _noticeJson(NoticeDto dto) => {
    ...dto.toJson(),
    'is_read': _isRead(dto),
  };

  ResponseBody _jsonBody(Object? body, [int statusCode = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  DioException _offlineError(RequestOptions options) => DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
    error: 'mock_offline',
  );

  Future<void> _delay(Duration d, RequestOptions options) async {
    if (d <= Duration.zero) return;
    final cancel = options.cancelToken;
    if (cancel == null) {
      await Future<void>.delayed(d);
      return;
    }
    await Future.any<void>([Future<void>.delayed(d), cancel.whenCancel]);
    if (cancel.isCancelled) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      );
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // 1. Connectivity first — offline takes precedence over everything else.
    // Awaited so an async probe (initial connectivity_plus detection) is
    // honored before the first mock request — no offline-start race.
    if (!await _isOnline()) {
      throw _offlineError(options);
    }

    final path = options.uri.path;
    final method = options.method.toUpperCase();

    // 2. Route resolution.
    final route = _resolveRoute(method, path);
    if (route == null) {
      return _jsonBody({'error': 'not_found'}, 404);
    }

    // 3. One-shot deterministic failure flags (consumed once).
    if (route.isGet && debugControls.failNextLoad) {
      debugControls.failNextLoad = false;
      await _delay(getDelay, options);
      return _jsonBody({'error': 'mock_load_failure'}, 500);
    }
    if (route.isPost && debugControls.failNextSave) {
      debugControls.failNextSave = false;
      await _delay(postDelay, options);
      return _jsonBody({'error': 'mock_save_failure'}, 500);
    }

    // 4. Delay.
    await _delay(route.isGet ? getDelay : postDelay, options);

    // 5. Response.
    switch (route.kind) {
      case _MockRouteKind.getNotices:
        final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
        final notices = debugControls.emptyResponse
            ? const <NoticeDto>[]
            : _notices
                  .where((n) => !unreadOnly || !_isRead(n))
                  .map(_noticeJson)
                  .toList();
        return _jsonBody({
          'server_time': _clock().toUtc().toIso8601String(),
          'notices': notices,
        });
      case _MockRouteKind.markRead:
        return _serialized(() async {
          final id = route.param!;
          final exists = _notices.any((n) => n.id == id);
          if (!exists) {
            return _jsonBody({'error': 'unknown_notice', 'id': id}, 404);
          }
          final candidate = {..._readIds, id};
          final failure = await _persist(candidate);
          if (failure != null) return failure;
          _publish(candidate);
          return _jsonBody({'id': id, 'is_read': true});
        });
      case _MockRouteKind.markUnread:
        return _serialized(() async {
          final id = route.param!;
          final exists = _notices.any((n) => n.id == id);
          if (!exists) {
            return _jsonBody({'error': 'unknown_notice', 'id': id}, 404);
          }
          final candidate = {..._readIds}..remove(id);
          final failure = await _persist(candidate);
          if (failure != null) return failure;
          _publish(candidate);
          return _jsonBody({'id': id, 'is_read': false});
        });
      case _MockRouteKind.markAllRead:
        return _serialized(() async {
          final updated = _notices.where((n) => !_isRead(n)).length;
          final candidate = {for (final n in _notices) n.id};
          final failure = await _persist(candidate);
          if (failure != null) return failure;
          _publish(candidate);
          return _jsonBody({'updated': updated});
        });
    }
  }

  /// Serializes mutating operations so concurrent saves compose instead of
  /// overwriting each other's read-modify-write cycle.
  Future<ResponseBody> _serialized(Future<ResponseBody> Function() op) {
    final run = _mutationQueue.then((_) => op());
    _mutationQueue = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Persists [candidate] before it is published to memory. Returns an error
  /// [ResponseBody] on storage failure, null on success (or no store).
  Future<ResponseBody?> _persist(Set<String> candidate) async {
    final store = _store;
    if (store == null) return null;
    final result = await store.saveReadIds(candidate);
    if (result.failureOrNull != null) {
      return _jsonBody({'error': 'storage_failure'}, 500);
    }
    return null;
  }

  void _publish(Set<String> candidate) {
    _readIds
      ..clear()
      ..addAll(candidate);
  }

  @override
  void close({bool force = false}) {}

  _MockRoute? _resolveRoute(String method, String path) {
    if (method == 'GET' && path == _basePath) {
      return const _MockRoute(_MockRouteKind.getNotices);
    }
    if (method == 'POST') {
      final segments = path.split('/').where((s) => s.isNotEmpty).toList();
      // /notices/read-all
      if (segments.length == 2 &&
          segments[0] == 'notices' &&
          segments[1] == 'read-all') {
        return const _MockRoute(_MockRouteKind.markAllRead);
      }
      // /notices/{id}/read and /notices/{id}/unread (BF02 bonus endpoint)
      if (segments.length == 3 &&
          segments[0] == 'notices' &&
          (segments[2] == 'read' || segments[2] == 'unread')) {
        return _MockRoute(
          segments[2] == 'read'
              ? _MockRouteKind.markRead
              : _MockRouteKind.markUnread,
          param: segments[1],
        );
      }
    }
    return null;
  }
}

enum _MockRouteKind { getNotices, markRead, markUnread, markAllRead }

class _MockRoute {
  const _MockRoute(this.kind, {this.param});

  final _MockRouteKind kind;
  final String? param;

  bool get isGet => kind == _MockRouteKind.getNotices;
  bool get isPost => kind != _MockRouteKind.getNotices;
}
