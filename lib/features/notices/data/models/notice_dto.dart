import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Wire DTO for a single notice record. Field names match the mock API /
/// bundled dataset schema exactly (`title_en`, `published_at`, ...).
///
/// Validation of values (category, timestamp format, non-empty text, unique
/// ids) is a mapper/repository concern — this type only guarantees shape.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,

    /// Optional BF03 attachment metadata — kept as [Object?] so the mapper
    /// owns ALL validation (absent/malformed ⇒ no attachment, never a parse
    /// failure). Backward compatible: old records simply omit the key.
    @JsonKey(name: 'attachment') Object? attachment,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, Object?> json) =>
      _$NoticeDtoFromJson(json);
}
