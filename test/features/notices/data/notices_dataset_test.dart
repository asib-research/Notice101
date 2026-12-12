import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';

void main() {
  late List<dynamic> rawNotices;
  late String rawJson;

  setUpAll(() {
    rawJson = File('assets/data/notices.json').readAsStringSync();
    rawNotices =
        (jsonDecode(rawJson) as Map<String, dynamic>)['notices'] as List;
  });

  group('bundled dataset', () {
    test('contains exactly 12 notices', () {
      expect(rawNotices, hasLength(12));
    });

    test('all ids are unique and stable n_xxx format', () {
      final ids = rawNotices.map((n) => (n as Map)['id'] as String).toList();
      expect(ids.toSet(), hasLength(12));
      for (final id in ids) {
        expect(id, matches(RegExp(r'^n_\d{3}$')));
      }
    });

    test('all categories are supported', () {
      final valid = NoticeCategory.values.map((c) => c.id).toSet();
      for (final n in rawNotices) {
        expect(valid, contains((n as Map)['category']));
      }
    });

    test('all published_at values are strict HH:mm:ss', () {
      final pattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$');
      for (final n in rawNotices) {
        expect(pattern.hasMatch((n as Map)['published_at'] as String), isTrue);
      }
    });

    test('every notice has non-empty bilingual title and body', () {
      for (final n in rawNotices) {
        final m = n as Map<String, dynamic>;
        for (final key in ['title_en', 'title_bn', 'body_en', 'body_bn']) {
          expect((m[key] as String).trim(), isNotEmpty, reason: '$key $m[id]');
        }
      }
    });

    test('supplied records n_001–n_005 are preserved', () {
      final byId = {for (final n in rawNotices) (n as Map)['id']: n};
      expect(byId['n_001']?['title_en'], 'Class rescheduled');
      expect(byId['n_001']?['is_read'], false);
      expect(byId['n_002']?['title_en'], 'Holiday notice');
      expect(byId['n_002']?['is_read'], true);
      expect(byId['n_003']?['title_en'], 'Exam reminder');
      expect(byId['n_003']?['is_read'], false);
      expect(byId['n_004']?['title_en'], 'App update available');
      expect(byId['n_004']?['is_read'], true);
      expect(byId['n_005']?['title_en'], 'Live class recording available');
      expect(byId['n_005']?['is_read'], true);
      expect(byId['n_001']?['published_at'], '09:45:00');
      expect(byId['n_005']?['published_at'], '19:00:00');
    });

    test('supplied Bangla fields match source-derived corrections', () {
      final byId = {for (final n in rawNotices) (n as Map)['id']: n};
      expect(byId['n_001']?['title_bn'], 'ক্লাসের সময় পরিবর্তন');
      expect(
        byId['n_001']?['body_bn'],
        'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      );
      expect(byId['n_002']?['title_bn'], 'ছুটির বিজ্ঞপ্তি');
      expect(byId['n_003']?['title_bn'], 'পরীক্ষার অনুস্মারক');
      expect(
        byId['n_003']?['body_bn'],
        'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।',
      );
      expect(byId['n_004']?['title_bn'], 'অ্যাপের নতুন সংস্করণ এসেছে');
      expect(byId['n_005']?['title_bn'], 'লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে');
    });

    test('read/unread distribution is mixed (5 unread)', () {
      final unread = rawNotices
          .where((n) => (n as Map)['is_read'] == false)
          .length;
      expect(unread, 5);
    });

    test('categories span classes, exams and general', () {
      final cats = rawNotices.map((n) => (n as Map)['category']).toSet();
      expect(cats, {'classes', 'exams', 'general'});
    });
  });

  group('NoticesDataset.parse', () {
    test('parses the real asset into 12 DTOs', () {
      final dtos = NoticesDataset.parse(rawJson);
      expect(dtos, hasLength(12));
      expect(dtos.first.id, 'n_001');
      expect(dtos.first.titleEn, 'Class rescheduled');
      expect(dtos.first.isRead, isFalse);
      expect(dtos.last.id, 'n_012');
    });

    test('throws FormatException on malformed JSON', () {
      expect(() => NoticesDataset.parse('{bad'), throwsFormatException);
    });

    test('throws FormatException when "notices" key missing', () {
      expect(() => NoticesDataset.parse('{"data": []}'), throwsFormatException);
    });

    test('throws FormatException on non-object item', () {
      expect(
        () => NoticesDataset.parse('{"notices": ["oops"]}'),
        throwsA(anything),
      );
    });
  });
}
