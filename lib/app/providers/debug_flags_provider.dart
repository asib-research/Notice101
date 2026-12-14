import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/mock_debug_controls.dart';

part 'debug_flags_provider.g.dart';

/// Deterministic mock failure/empty controls shared with the mock transport.
/// Debug-build demonstration UI arrives in Phase 10; this provider only
/// exposes the controls — it is not reachable from release UI.
@Riverpod(keepAlive: true)
MockDebugControls mockDebugControls(Ref ref) => MockDebugControls();

/// Monotonic revision bumped on every debug-flag mutation. Lets stateless
/// debug UI rebuild its flag indicators without owning mutable widget state.
@Riverpod(keepAlive: true)
class DebugControlsRevision extends _$DebugControlsRevision {
  @override
  int build() => 0;

  void bump() => state++;
}
