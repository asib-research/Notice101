import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/notice_dto.dart';

/// Loads and parses the bundled notice dataset (`assets/data/notices.json`).
///
/// The asset is read-only — read state is never written back to it.
abstract final class NoticesDataset {
  static const assetPath = 'assets/data/notices.json';

  /// Loads the dataset from the asset bundle (app runtime).
  static Future<List<NoticeDto>> load() async {
    final raw = await rootBundle.loadString(assetPath);
    return parse(raw);
  }

  /// Parses raw JSON into DTOs. Pure — usable in unit tests without a
  /// Flutter binding. Throws [FormatException] on malformed structure.
  static List<NoticeDto> parse(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      throw FormatException('notices.json is not valid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?> || decoded['notices'] is! List) {
      throw const FormatException(
        'notices.json must be an object with a "notices" list',
      );
    }
    final list = decoded['notices']! as List;
    return [
      for (final item in list)
        NoticeDto.fromJson(Map<String, Object?>.from(item as Map)),
    ];
  }
}
