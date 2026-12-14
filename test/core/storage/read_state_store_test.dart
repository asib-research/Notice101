import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late SharedPreferencesReadStateStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = SharedPreferencesReadStateStore(prefs);
  });

  group('readReadIds', () {
    test('missing key returns null — distinct from stored empty set', () async {
      final result = await store.readReadIds();
      expect(result.valueOrNull, isNull);
    });

    test('round-trips saved ids deterministically (sorted, deduped)', () async {
      await store.saveReadIds({'n_010', 'n_002', 'n_001'});
      final result = await store.readReadIds();
      expect(result.valueOrNull, {'n_001', 'n_002', 'n_010'});
      final raw = jsonDecode(
        prefs.getString(SharedPreferencesReadStateStore.storageKey)!,
      ) as Map;
      expect(raw['read_ids'], ['n_001', 'n_002', 'n_010']);
    });

    test('corrupt JSON returns ParseFailure, not empty success', () async {
      await prefs.setString(
        SharedPreferencesReadStateStore.storageKey,
        '{not json',
      );
      final result = await store.readReadIds();
      expect(result.failureOrNull, isA<ParseFailure>());
    });

    test('wrong payload shape returns ParseFailure', () async {
      await prefs.setString(
        SharedPreferencesReadStateStore.storageKey,
        '["n_001"]',
      );
      var result = await store.readReadIds();
      expect(result.failureOrNull, isA<ParseFailure>());

      await prefs.setString(
        SharedPreferencesReadStateStore.storageKey,
        jsonEncode({'read_ids': 'n_001'}),
      );
      result = await store.readReadIds();
      expect(result.failureOrNull, isA<ParseFailure>());

      await prefs.setString(
        SharedPreferencesReadStateStore.storageKey,
        jsonEncode({
          'read_ids': ['n_001', 42],
        }),
      );
      result = await store.readReadIds();
      expect(result.failureOrNull, isA<ParseFailure>());
    });
  });

  group('saveReadIds', () {
    test('empty set persists valid empty payload', () async {
      await store.saveReadIds({});
      final result = await store.readReadIds();
      expect(result.valueOrNull, isEmpty);
      expect(
        prefs.getString(SharedPreferencesReadStateStore.storageKey),
        isNotNull,
      );
    });

    test('overwrite replaces previous set (bulk semantics)', () async {
      await store.saveReadIds({'n_001', 'n_002'});
      await store.saveReadIds({'n_003'});
      final result = await store.readReadIds();
      expect(result.valueOrNull, {'n_003'});
    });
  });
}
