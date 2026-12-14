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
      attachment: _attachment(dto),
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

  /// BF03: parses optional attachment metadata. Invalid or malformed
  /// attachment payloads degrade to `null` (no chip) rather than failing the
  /// whole notice — the chip renders only when metadata is fully valid.
  /// Wire schema: `{"name": "file.pdf", "type": "pdf"|"image"|"doc",
  /// "url": "https://…"?}`. [url] is optional fictional link metadata —
  /// display-only, never requested.
  static NoticeAttachment? _attachment(NoticeDto dto) {
    final raw = dto.attachment;
    if (raw is! Map) return null;
    final name = raw['name'];
    final type = raw['type'];
    final url = raw['url'];
    if (name is! String ||
        name.trim().isEmpty ||
        type is! String ||
        !_attachmentTypes.contains(type) ||
        (url != null && (url is! String || !url.startsWith('https://')))) {
      return null;
    }
    return NoticeAttachment(name: name, type: type, url: url as String?);
  }

  static const _attachmentTypes = {'pdf', 'image', 'doc'};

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
