import 'notice_category.dart';

/// Optional display-only attachment metadata (Phase 12 BF03). Filenames are
/// fictional — there is no download, viewer, or navigation. [type] is one of
/// the wire values validated by the mapper (`pdf`, `image`, `doc`).
class NoticeAttachment {
  const NoticeAttachment({required this.name, required this.type, this.url});

  final String name;
  final String type;

  /// Optional fictional link target (BF03). Display-only metadata — never
  /// fetched, opened, or navigated to; validated non-empty https URL when
  /// present.
  final String? url;

  @override
  bool operator ==(Object other) =>
      other is NoticeAttachment &&
      other.name == name &&
      other.type == type &&
      other.url == url;

  @override
  int get hashCode => Object.hash(name, type, url);
}

/// Immutable notice entity. Pure Dart — no JSON, transport, or persistence
/// concerns live here; those belong to the data layer.
///
/// [publishedAt] keeps the raw `HH:mm:ss` value from the dataset (time-only,
/// no dates exist in the source). Formatting for display is a presentation
/// concern.
class Notice {
  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.attachment,
  });

  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;
  final NoticeAttachment? attachment;

  /// Returns a copy with [isRead] applied. The only mutable-looking
  /// transition allowed; everything else is set at construction.
  Notice copyWith({bool? isRead}) {
    return Notice(
      id: id,
      category: category,
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead ?? this.isRead,
      attachment: attachment,
    );
  }

  /// Localized title/body selection is intentionally NOT here — locale is a
  /// presentation concern. Callers pick the field pair they need.

  @override
  bool operator ==(Object other) {
    return other is Notice &&
        other.id == id &&
        other.category == category &&
        other.titleEn == titleEn &&
        other.titleBn == titleBn &&
        other.bodyEn == bodyEn &&
        other.bodyBn == bodyBn &&
        other.publishedAt == publishedAt &&
        other.isRead == isRead &&
        other.attachment == attachment;
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    titleEn,
    titleBn,
    bodyEn,
    bodyBn,
    publishedAt,
    isRead,
    attachment,
  );

  @override
  String toString() =>
      'Notice(id: $id, category: ${category.id}, '
      'isRead: $isRead, publishedAt: $publishedAt)';
}
