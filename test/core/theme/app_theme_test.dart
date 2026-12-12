import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses official palette', () {
      final theme = AppTheme.light();

      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.primary, const Color(0xFF0891B2));
      expect(theme.colorScheme.error, const Color(0xFFE5484D));
      expect(theme.colorScheme.onSurface, const Color(0xFF0F2530));
      expect(theme.brightness, Brightness.light);
    });

    test('dark theme differs and stays legible', () {
      final dark = AppTheme.dark();
      final light = AppTheme.light();

      expect(dark.brightness, Brightness.dark);
      expect(
        dark.scaffoldBackgroundColor,
        isNot(light.scaffoldBackgroundColor),
      );
      expect(dark.colorScheme.primary, light.colorScheme.primary);
    });

    test('registers AppThemeExtension in both themes', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        expect(theme.extension<AppThemeExtension>(), isA<AppThemeExtension>());
      }
    });
  });
}
