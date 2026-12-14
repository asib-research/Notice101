// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Authoritative notices ViewModel. Single owner of the notice collection,
/// filter, expansion, pending ops, and recoverable failures.
///
/// Concurrency strategy (simplified per Phase 09 — see TECHNICAL_DECISIONS):
/// - Mutations are serialized through [_opQueue]: at most one save executes
///   at a time, so snapshots can never overlap and rollback is always safe.
/// - `pendingOps` guards duplicate requests (double taps, repeated Retry).
/// - `_fetchEpoch` discards stale GET responses; refresh merges keep local
///   read flags for ids covered by pending ops.
/// - `bulk` pending blocks new individual saves (the bulk covers them);
///   individual pending ops do NOT block bulk — its execution-time snapshot
///   simply excludes already-read ids.

@ProviderFor(NoticesNotifier)
final noticesProvider = NoticesNotifierProvider._();

/// Authoritative notices ViewModel. Single owner of the notice collection,
/// filter, expansion, pending ops, and recoverable failures.
///
/// Concurrency strategy (simplified per Phase 09 — see TECHNICAL_DECISIONS):
/// - Mutations are serialized through [_opQueue]: at most one save executes
///   at a time, so snapshots can never overlap and rollback is always safe.
/// - `pendingOps` guards duplicate requests (double taps, repeated Retry).
/// - `_fetchEpoch` discards stale GET responses; refresh merges keep local
///   read flags for ids covered by pending ops.
/// - `bulk` pending blocks new individual saves (the bulk covers them);
///   individual pending ops do NOT block bulk — its execution-time snapshot
///   simply excludes already-read ids.
final class NoticesNotifierProvider
    extends $NotifierProvider<NoticesNotifier, NoticesUiState> {
  /// Authoritative notices ViewModel. Single owner of the notice collection,
  /// filter, expansion, pending ops, and recoverable failures.
  ///
  /// Concurrency strategy (simplified per Phase 09 — see TECHNICAL_DECISIONS):
  /// - Mutations are serialized through [_opQueue]: at most one save executes
  ///   at a time, so snapshots can never overlap and rollback is always safe.
  /// - `pendingOps` guards duplicate requests (double taps, repeated Retry).
  /// - `_fetchEpoch` discards stale GET responses; refresh merges keep local
  ///   read flags for ids covered by pending ops.
  /// - `bulk` pending blocks new individual saves (the bulk covers them);
  ///   individual pending ops do NOT block bulk — its execution-time snapshot
  ///   simply excludes already-read ids.
  NoticesNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesNotifierHash();

  @$internal
  @override
  NoticesNotifier create() => NoticesNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesUiState>(value),
    );
  }
}

String _$noticesNotifierHash() => r'c0526abd7b5685415fc07468063faa2984030fa1';

/// Authoritative notices ViewModel. Single owner of the notice collection,
/// filter, expansion, pending ops, and recoverable failures.
///
/// Concurrency strategy (simplified per Phase 09 — see TECHNICAL_DECISIONS):
/// - Mutations are serialized through [_opQueue]: at most one save executes
///   at a time, so snapshots can never overlap and rollback is always safe.
/// - `pendingOps` guards duplicate requests (double taps, repeated Retry).
/// - `_fetchEpoch` discards stale GET responses; refresh merges keep local
///   read flags for ids covered by pending ops.
/// - `bulk` pending blocks new individual saves (the bulk covers them);
///   individual pending ops do NOT block bulk — its execution-time snapshot
///   simply excludes already-read ids.

abstract class _$NoticesNotifier extends $Notifier<NoticesUiState> {
  NoticesUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesUiState, NoticesUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesUiState, NoticesUiState>,
              NoticesUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Derived: notices visible under the active filter (incl. temporary
/// expanded-read retention under Unread). Never duplicated state.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// Derived: notices visible under the active filter (incl. temporary
/// expanded-read retention under Unread). Never duplicated state.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// Derived: notices visible under the active filter (incl. temporary
  /// expanded-read retention under Unread). Never duplicated state.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'77369e2b005779cca4236e4a18b1272d718a0683';

/// Derived: reactive unread badge count.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Derived: reactive unread badge count.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Derived: reactive unread badge count.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'9583ecbd47f4be657f34ae3747ac70618d863bc0';
