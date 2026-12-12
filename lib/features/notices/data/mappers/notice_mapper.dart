import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../models/notice_dto.dart';

/// Canonical DTO → domain mapping. All wire-format concerns (field names,
/// category strings, timestamp validation) are resolved here; malformed data
/// throws [FormatException] which the repository maps to [ParseFailure].
abstract final class NoticeMapper {
  static final RegExp _timePattern = RegExp(
    r'^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$',
  );

  static Notice toDomain(NoticeDto dto) {
    _validate(dto);
    return Notice(
      id: dto.id,
      category: _category(dto.category),
      titleEn: dto.titleEn,
      titleBn: dto.titleBn,
      bodyEn: dto.bodyEn,
      bodyBn: dto.bodyBn,
      publishedAt: dto.publishedAt,
      isRead: dto.isRead,
    );
  }

  /// Maps a collection, additionally enforcing unique ids across the list.
  static List<Notice> toDomainList(List<NoticeDto> dtos) {
    final seen = <String>{};
    return [
      for (final dto in dtos)
        if (seen.add(dto.id)) toDomain(dto) else _duplicate(dto.id),
    ];
  }

  static Never _duplicate(String id) =>
      throw FormatException('duplicate notice id: $id');

  static NoticeCategory _category(String raw) {
    for (final c in NoticeCategory.values) {
      if (c.id == raw) return c;
    }
    throw FormatException('unsupported notice category: $raw');
  }

  static void _validate(NoticeDto dto) {
    if (dto.id.trim().isEmpty) {
      throw const FormatException('notice id must not be empty');
    }
    if (dto.titleEn.trim().isEmpty ||
        dto.titleBn.trim().isEmpty ||
        dto.bodyEn.trim().isEmpty ||
        dto.bodyBn.trim().isEmpty) {
      throw FormatException('notice ${dto.id} has empty text content');
    }
    if (!_timePattern.hasMatch(dto.publishedAt)) {
      throw FormatException(
        'notice ${dto.id} has invalid published_at: ${dto.publishedAt}',
      );
    }
  }
}
