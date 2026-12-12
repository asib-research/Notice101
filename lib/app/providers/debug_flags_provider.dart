import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../features/notices/data/datasources/mock_debug_controls.dart';

part 'debug_flags_provider.g.dart';

/// Deterministic mock failure/empty controls shared with the mock transport.
/// Debug-build demonstration UI arrives in Phase 10; this provider only
/// exposes the controls — it is not reachable from release UI.
@Riverpod(keepAlive: true)
MockDebugControls mockDebugControls(Ref ref) => MockDebugControls();
