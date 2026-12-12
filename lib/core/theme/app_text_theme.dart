import 'package:material_ui/material_ui.dart';

/// Centralized text styles. Sizes are project decisions (unspecified by brief);
/// Bangla glyphs fall back to the platform font automatically.
abstract final class AppTextTheme {
  static TextTheme build(Color onSurface, Color muted) {
    TextStyle style(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
    }) => TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );

    return TextTheme(
      headlineMedium: style(22, FontWeight.w700, onSurface, height: 1.3),
      titleLarge: style(16, FontWeight.w700, onSurface, height: 1.35),
      titleMedium: style(15, FontWeight.w600, onSurface, height: 1.35),
      bodyMedium: style(14, FontWeight.w400, onSurface, height: 1.45),
      bodySmall: style(12, FontWeight.w400, muted, height: 1.4),
      labelLarge: style(14, FontWeight.w600, onSurface, height: 1.2),
    );
  }
}
