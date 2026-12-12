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
