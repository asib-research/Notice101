import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/mock_http_adapter.dart';
import '../datasources/notices_api_data_source.dart';
import '../mappers/notice_mapper.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticesApiDataSource api,
    required MockHttpAdapter mockAdapter,
    // ignore: prefer_initializing_formals
  }) : _api = api,
       // ignore: prefer_initializing_formals
       _mockAdapter = mockAdapter;

  final NoticesApiDataSource _api;
  final MockHttpAdapter _mockAdapter;

  @override
  Future<Result<List<Notice>>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final dto = await _api.fetchNotices(unreadOnly: unreadOnly);
      return Success(NoticeMapper.toDomainList(dto.notices));
    } catch (e) {
      return FailureResult(_mapError(e));
    }
  }

  @override
  Future<Result<Notice>> markNoticeRead(String id) async {
    try {
      await _api.markNoticeRead(id);
      final dto = _mockAdapter.noticeById(id);
      if (dto == null) {
        return const FailureResult(ServerFailure(message: 'unknown_notice'));
      }
      return Success(NoticeMapper.toDomain(dto));
    } catch (e) {
      return FailureResult(_mapError(e));
    }
  }

  @override
  Future<Result<Notice>> markNoticeUnread(String id) async {
    try {
      await _api.markNoticeUnread(id);
      final dto = _mockAdapter.noticeById(id);
      if (dto == null) {
        return const FailureResult(ServerFailure(message: 'unknown_notice'));
      }
      return Success(NoticeMapper.toDomain(dto));
    } catch (e) {
      return FailureResult(_mapError(e));
    }
  }

  @override
  Future<Result<int>> markAllNoticesRead() async {
    try {
      final dto = await _api.markAllNoticesRead();
      return Success(dto.updated);
    } catch (e) {
      return FailureResult(_mapError(e));
    }
  }

  Failure _mapError(Object error) {
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => NetworkFailure(
          message: error.message,
        ),
        DioExceptionType.badResponse =>
          error.response?.data is Map &&
                  (error.response!.data as Map)['error'] == 'storage_failure'
              ? const StorageFailure(message: 'read-state persistence failed')
              : ServerFailure(
                  message: error.message,
                  statusCode: error.response?.statusCode,
                ),
        DioExceptionType.cancel => const NetworkFailure(message: 'cancelled'),
        _ => UnknownFailure(message: error.message),
      };
    }
    if (error is FormatException || error is TypeError) {
      return ParseFailure(message: error.toString());
    }
    return UnknownFailure(message: error.toString());
  }
}
