import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/models/api_responses.dart';
import 'package:notice_101/features/notices/data/models/notice_dto.dart';

void main() {
  const dto = NoticeDto(
    id: 'n_001',
    category: 'classes',
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Body EN',
    bodyBn: 'Body BN',
    publishedAt: '09:45:00',
    isRead: false,
  );

  group('NoticeDto JSON', () {
    test('round-trips with exact wire field names', () {
      final json = dto.toJson();
      expect(json['title_en'], 'Class rescheduled');
      expect(json['title_bn'], 'ক্লাসের সময় পরিবর্তন');
      expect(json['body_en'], 'Body EN');
      expect(json['body_bn'], 'Body BN');
      expect(json['published_at'], '09:45:00');
      expect(json['is_read'], false);
      expect(json['category'], 'classes');
      expect(NoticeDto.fromJson(json), dto);
    });

    test('fromJson requires all fields', () {
      expect(() => NoticeDto.fromJson({'id': 'x'}), throwsA(anything));
    });
  });

  group('response DTOs', () {
    test('NoticesResponseDto parses server_time + notices', () {
      final response = NoticesResponseDto.fromJson({
        'server_time': '2026-01-01T00:00:00.000Z',
        'notices': [dto.toJson()],
      });
      expect(response.serverTime, '2026-01-01T00:00:00.000Z');
      expect(response.notices.single.id, 'n_001');
    });

    test('NoticeReadResponseDto parses is_read wire name', () {
      final r = NoticeReadResponseDto.fromJson({
        'id': 'n_001',
        'is_read': true,
      });
      expect(r.id, 'n_001');
      expect(r.isRead, isTrue);
      expect(r.toJson()['is_read'], true);
    });

    test('NoticesReadAllResponseDto parses updated', () {
      final r = NoticesReadAllResponseDto.fromJson({'updated': 7});
      expect(r.updated, 7);
    });
  });
}
