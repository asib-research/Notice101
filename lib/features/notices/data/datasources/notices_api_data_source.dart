import 'package:dio/dio.dart';

import '../models/api_responses.dart';

/// Typed wrapper around the four mock endpoints. Transport errors surface as
/// [DioException]; the repository owns failure mapping.
class NoticesApiDataSource {
  // ignore: prefer_initializing_formals
  NoticesApiDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// `GET /notices` — all notices, or only unread when [unreadOnly].
  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, Object?>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  /// `POST /notices/{id}/read`.
  Future<NoticeReadResponseDto> markNoticeRead(String id) async {
    final response = await _dio.post<Map<String, Object?>>('/notices/$id/read');
    return NoticeReadResponseDto.fromJson(response.data!);
  }

  /// `POST /notices/{id}/unread` — Phase 12 BF02 bonus endpoint.
  Future<NoticeReadResponseDto> markNoticeUnread(String id) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/notices/$id/unread',
    );
    return NoticeReadResponseDto.fromJson(response.data!);
  }

  /// `POST /notices/read-all`.
  Future<NoticesReadAllResponseDto> markAllNoticesRead() async {
    final response = await _dio.post<Map<String, Object?>>('/notices/read-all');
    return NoticesReadAllResponseDto.fromJson(response.data!);
  }
}
