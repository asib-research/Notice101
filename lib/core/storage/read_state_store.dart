import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../errors/failures.dart';
import '../errors/result.dart';

/// Durable store for the set of notice ids marked as read.
///
/// Contract is injectable; [SharedPreferencesReadStateStore] is the only
/// SharedPreferences implementation. The mock adapter's in-memory read set is
/// the runtime source of truth — this store is its durable mirror.
abstract interface class ReadStateStore {
  /// Returns persisted read ids. Missing key ⇒ empty set (valid first launch).
  /// Corrupted payloads and plugin failures return [FailureResult] — they are
  /// never silently treated as a successful empty read.
  Future<Result<Set<String>>> readReadIds();

  /// Atomically replaces the persisted read-id set (single JSON value write).
  Future<Result<void>> saveReadIds(Set<String> ids);
}

/// SharedPreferences-backed [ReadStateStore].
///
/// Schema: key `notice_101.read_ids.v1` → JSON object
/// `{"read_ids": ["n_001", ...]}` with ids sorted for determinism. Only `true`
/// flags are stored; an absent id means unread. Full notice objects are never
/// persisted — the bundled dataset remains the content source of truth.
class SharedPreferencesReadStateStore implements ReadStateStore {
  SharedPreferencesReadStateStore(this._prefs);

  static const storageKey = 'notice_101.read_ids.v1';

  final SharedPreferences _prefs;

  @override
  Future<Result<Set<String>>> readReadIds() async {
    final String? raw;
    try {
      raw = _prefs.getString(storageKey);
    } catch (e) {
      return FailureResult(StorageFailure(message: e.toString()));
    }
    if (raw == null) return const Success(<String>{});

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
