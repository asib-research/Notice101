import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_provider.g.dart';

/// App-level theme preference (system/light/dark).
///
/// Session-scoped: persistence is intentionally omitted for this
/// assessment — read-state storage is never mixed with UI preferences
/// (documented Phase 11 decision). Riverpod remains the single source of
/// truth for the preference during the session.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}
