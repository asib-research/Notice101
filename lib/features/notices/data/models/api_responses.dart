import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_dto.dart';

part 'api_responses.freezed.dart';
part 'api_responses.g.dart';

/// `GET /notices` (and `?filter=unread`) response body.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, Object?> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read` response body.
@freezed
abstract class NoticeReadResponseDto with _$NoticeReadResponseDto {
  const factory NoticeReadResponseDto({
    required String id,
    @JsonKey(name: 'is_read') required bool isRead,
  }) = _NoticeReadResponseDto;

  factory NoticeReadResponseDto.fromJson(Map<String, Object?> json) =>
      _$NoticeReadResponseDtoFromJson(json);
}

/// `POST /notices/read-all` response body.
@freezed
abstract class NoticesReadAllResponseDto with _$NoticesReadAllResponseDto {
  const factory NoticesReadAllResponseDto({required int updated}) =
      _NoticesReadAllResponseDto;

  factory NoticesReadAllResponseDto.fromJson(Map<String, Object?> json) =>
      _$NoticesReadAllResponseDtoFromJson(json);
}
