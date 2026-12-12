import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

/// Online status derived from connectivity_plus. This is the mock API's
/// offline *simulation* signal only — it does NOT prove real internet
/// reachability (no external probes exist in this app).
@Riverpod(keepAlive: true)
Stream<bool> connectivity(Ref ref) async* {
  final connectivity = Connectivity();
  yield _isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOnline);
}

bool _isOnline(List<ConnectivityResult> results) =>
    results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);
