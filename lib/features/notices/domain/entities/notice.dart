import 'notice_category.dart';

class NoticeAttachment {
  const NoticeAttachment({required this.name, required this.type, this.url});

  final String name;
  final String type;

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
