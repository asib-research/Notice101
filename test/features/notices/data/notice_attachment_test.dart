import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/data/mappers/notice_mapper.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

NoticeDto _dto(Map<String, Object?> json) => NoticeDto.fromJson(json);

void main() {
  Map<String, Object?> baseJson() => {
    'id': 'n_x',
    'category': 'general',
    'title_en': 'T',
    'title_bn': 'T',
    'body_en': 'B',
    'body_bn': 'B',
    'published_at': '10:00:00',
    'is_read': false,
  };

  group('BF03 attachment parsing', () {
    test('absent attachment → null', () {
      final n = NoticeMapper.toDomain(_dto(baseJson()));
      expect(n.attachment, isNull);
    });

    test('valid attachment maps to domain entity', () {
      final json = baseJson()
        ..['attachment'] = {'name': 'schedule.pdf', 'type': 'pdf'};
      final n = NoticeMapper.toDomain(_dto(json));
      expect(n.attachment?.name, 'schedule.pdf');
      expect(n.attachment?.type, 'pdf');
    });

    test('each supported type maps', () {
      for (final type in ['pdf', 'image', 'doc']) {
        final json = baseJson()
          ..['attachment'] = {'name': 'f.$type', 'type': type};
        expect(NoticeMapper.toDomain(_dto(json)).attachment?.type, type);
      }
    });

    test('attachment url is optional validated https link metadata', () {
      NoticeAttachment? parse(Map<String, Object?> att) =>
          NoticeMapper.toDomain(_dto(baseJson()..['attachment'] = att))
              .attachment;

      expect(
        parse({
          'name': 'a.pdf',
          'type': 'pdf',
          'url': 'https://files.notice101.local/a.pdf',
        })?.url,
        'https://files.notice101.local/a.pdf',
      );
      // url absent → still valid, url null.
      expect(parse({'name': 'a.pdf', 'type': 'pdf'})?.url, isNull);
      // Invalid urls invalidate the whole attachment (no chip).
      for (final bad in ['http://insecure', 'notaurl', 42, '']) {
        expect(
          parse({'name': 'a.pdf', 'type': 'pdf', 'url': bad}),
          isNull,
          reason: 'url: $bad',
        );
      }
    });

    test('bundled dataset attachments carry fictional https urls', () {
      final dtos = NoticesDataset.parse(
        File('assets/data/notices.json').readAsStringSync(),
      );
      final withAtt = NoticeMapper.toDomainList(dtos)
          .where((n) => n.attachment != null);
      for (final n in withAtt) {
        expect(n.attachment!.url, startsWith('https://'));
      }
    });

    test('malformed attachments degrade to null (no chip)', () {
      final cases = <Object?>[
        {'name': 'x.pdf'}, // missing type
        {'type': 'pdf'}, // missing name
        {'name': '', 'type': 'pdf'}, // empty name
        {'name': 'x.pdf', 'type': 'exe'}, // unsupported type
        {'name': 42, 'type': 'pdf'}, // wrong name type
        'not-a-map', // wrong payload shape
      ];
      for (final bad in cases) {
        final json = baseJson()..['attachment'] = bad;
        final n = NoticeMapper.toDomain(_dto(json));
        expect(n.attachment, isNull, reason: 'case: $bad');
      }
    });

    test('copyWith preserves attachment; equality includes it', () {
      final a = NoticeAttachment(name: 'a.pdf', type: 'pdf');
      final n1 = NoticeMapper.toDomain(
        _dto(baseJson()..['attachment'] = {'name': 'a.pdf', 'type': 'pdf'}),
      );
      final n2 = n1.copyWith(isRead: true);
      expect(n2.attachment, a);
      expect(n2, isNot(n1));
      final n3 = Notice(
        id: n1.id,
        category: n1.category,
        titleEn: n1.titleEn,
        titleBn: n1.titleBn,
        bodyEn: n1.bodyEn,
        bodyBn: n1.bodyBn,
        publishedAt: n1.publishedAt,
        isRead: n1.isRead,
        attachment: const NoticeAttachment(name: 'other.pdf', type: 'pdf'),
      );
      expect(n3, isNot(n1));
    });

    test(
      'bundled dataset: 12 notices, attachments only on suitable records',
      () {
        final dtos = NoticesDataset.parse(
          File('assets/data/notices.json').readAsStringSync(),
        );
        final notices = NoticeMapper.toDomainList(dtos);
        expect(notices, hasLength(12));
        final withAttachment = notices.where((n) => n.attachment != null);
        expect(withAttachment, isNotEmpty);
        expect(withAttachment.length, lessThanOrEqualTo(12));
        // Every attachment in the dataset is valid metadata.
        for (final n in withAttachment) {
          expect(n.attachment!.name, isNotEmpty);
          expect(['pdf', 'image', 'doc'], contains(n.attachment!.type));
        }
      },
    );

    test('DTO json round-trips attachment field', () {
      final json = baseJson()
        ..['attachment'] = {'name': 'x.pdf', 'type': 'pdf'};
      final dto = NoticeDto.fromJson(json);
      expect((dto.attachment! as Map)['name'], 'x.pdf');
      expect(jsonEncode(dto.toJson()), contains('attachment'));
    });
  });
}
