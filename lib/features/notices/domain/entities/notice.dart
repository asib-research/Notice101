import 'notice_category.dart';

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
  });

  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final String publishedAt;
  final bool isRead;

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
        other.isRead == isRead;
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
  );

  @override
  String toString() =>
      'Notice(id: $id, category: ${category.id}, '
      'isRead: $isRead, publishedAt: $publishedAt)';
}
