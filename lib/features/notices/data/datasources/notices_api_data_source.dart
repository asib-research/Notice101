import 'package:dio/dio.dart';

import '../models/api_responses.dart';

class NoticesApiDataSource {
  // ignore: prefer_initializing_formals
  NoticesApiDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, Object?>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<NoticeReadResponseDto> markNoticeRead(String id) async {
    final response = await _dio.post<Map<String, Object?>>('/notices/$id/read');
    return NoticeReadResponseDto.fromJson(response.data!);
  }

  Future<NoticeReadResponseDto> markNoticeUnread(String id) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/notices/$id/unread',
    );
    return NoticeReadResponseDto.fromJson(response.data!);
  }

  Future<NoticesReadAllResponseDto> markAllNoticesRead() async {
    final response = await _dio.post<Map<String, Object?>>('/notices/read-all');
    return NoticesReadAllResponseDto.fromJson(response.data!);
  }
}
