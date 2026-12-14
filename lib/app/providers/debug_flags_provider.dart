import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/mock_debug_controls.dart';

part 'debug_flags_provider.g.dart';

@Riverpod(keepAlive: true)
MockDebugControls mockDebugControls(Ref ref) => MockDebugControls();

@Riverpod(keepAlive: true)
class DebugControlsRevision extends _$DebugControlsRevision {
  @override
  int build() => 0;

  void bump() => state++;
}
