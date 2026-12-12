// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Online status derived from connectivity_plus. This is the mock API's
/// offline *simulation* signal only — it does NOT prove real internet
/// reachability (no external probes exist in this app).

@ProviderFor(connectivity)
final connectivityProvider = ConnectivityProvider._();

/// Online status derived from connectivity_plus. This is the mock API's
/// offline *simulation* signal only — it does NOT prove real internet
/// reachability (no external probes exist in this app).

final class ConnectivityProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Online status derived from connectivity_plus. This is the mock API's
  /// offline *simulation* signal only — it does NOT prove real internet
  /// reachability (no external probes exist in this app).
  ConnectivityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return connectivity(ref);
  }
}

String _$connectivityHash() => r'fca8668498b93fb964ba1ad475115101510eb125';
