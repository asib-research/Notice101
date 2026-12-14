// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_flags_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Deterministic mock failure/empty controls shared with the mock transport.
/// Debug-build demonstration UI arrives in Phase 10; this provider only
/// exposes the controls — it is not reachable from release UI.

@ProviderFor(mockDebugControls)
final mockDebugControlsProvider = MockDebugControlsProvider._();

/// Deterministic mock failure/empty controls shared with the mock transport.
/// Debug-build demonstration UI arrives in Phase 10; this provider only
/// exposes the controls — it is not reachable from release UI.

final class MockDebugControlsProvider
    extends
        $FunctionalProvider<
          MockDebugControls,
          MockDebugControls,
          MockDebugControls
        >
    with $Provider<MockDebugControls> {
  /// Deterministic mock failure/empty controls shared with the mock transport.
  /// Debug-build demonstration UI arrives in Phase 10; this provider only
  /// exposes the controls — it is not reachable from release UI.
  MockDebugControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockDebugControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockDebugControlsHash();

  @$internal
  @override
  $ProviderElement<MockDebugControls> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockDebugControls create(Ref ref) {
    return mockDebugControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockDebugControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockDebugControls>(value),
    );
  }
}

String _$mockDebugControlsHash() => r'ef5f2ca829771e56b8705311047c587824c001f6';

/// Monotonic revision bumped on every debug-flag mutation. Lets stateless
/// debug UI rebuild its flag indicators without owning mutable widget state.

@ProviderFor(DebugControlsRevision)
final debugControlsRevisionProvider = DebugControlsRevisionProvider._();

/// Monotonic revision bumped on every debug-flag mutation. Lets stateless
/// debug UI rebuild its flag indicators without owning mutable widget state.
final class DebugControlsRevisionProvider
    extends $NotifierProvider<DebugControlsRevision, int> {
  /// Monotonic revision bumped on every debug-flag mutation. Lets stateless
  /// debug UI rebuild its flag indicators without owning mutable widget state.
  DebugControlsRevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugControlsRevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugControlsRevisionHash();

  @$internal
  @override
  DebugControlsRevision create() => DebugControlsRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$debugControlsRevisionHash() =>
    r'c6dd6f642c19558065baf951e3e9d1f28801799c';

/// Monotonic revision bumped on every debug-flag mutation. Lets stateless
/// debug UI rebuild its flag indicators without owning mutable widget state.

abstract class _$DebugControlsRevision extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
