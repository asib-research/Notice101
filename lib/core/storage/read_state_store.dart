import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../errors/failures.dart';
import '../errors/result.dart';

abstract interface class ReadStateStore {
  Future<Result<Set<String>?>> readReadIds();

  Future<Result<void>> saveReadIds(Set<String> ids);
}

class SharedPreferencesReadStateStore implements ReadStateStore {
  SharedPreferencesReadStateStore(this._prefs);

  static const storageKey = 'notice_101.read_ids.v1';

  final SharedPreferences _prefs;

  @override
  Future<Result<Set<String>?>> readReadIds() async {
    final String? raw;
    try {
      raw = _prefs.getString(storageKey);
    } catch (e) {
      return FailureResult(StorageFailure(message: e.toString()));
    }
    if (raw == null) return const Success(null);

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      return FailureResult(ParseFailure(message: e.message));
    }
    if (decoded is! Map<String, Object?> ||
        decoded['read_ids'] is! List ||
        (decoded['read_ids']! as List).any((e) => e is! String)) {
      return const FailureResult(
        ParseFailure(message: 'corrupt read_ids payload'),
      );
    }
    return Success({
      for (final id in decoded['read_ids']! as List) id as String,
    });
  }

  @override
  Future<Result<void>> saveReadIds(Set<String> ids) async {
    final sorted = ids.toList()..sort();
    try {
      final ok = await _prefs.setString(
        storageKey,
        jsonEncode({'read_ids': sorted}),
      );
      if (!ok) {
        return const FailureResult(
          StorageFailure(message: 'setString returned false'),
        );
      }
      return const Success(null);
    } catch (e) {
      return FailureResult(StorageFailure(message: e.toString()));
    }
  }
}
