import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_theme.dart';

/// WCAG 2.x relative-luminance contrast ratio.
double _contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    final r = ch(c.r), g = ch(c.g), bl = ch(c.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * bl;
  }

  final l1 = lum(a), l2 = lum(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('WCAG AA contrast (4.5:1 normal text)', () {
    test('light theme semantic pairs', () {
      final theme = AppTheme.light();
      final ext = theme.extension<AppThemeExtension>()!;
      final pairs = <String, double>{
        'accentText/surface': _contrast(
          ext.accentText,
          theme.colorScheme.surface,
        ),
        'accentText/accentSurface': _contrast(
          ext.accentText,
          ext.accentSurface,
        ),
        'onSurface/surface': _contrast(
          theme.colorScheme.onSurface,
          theme.colorScheme.surface,
        ),
        'mutedText/surface': _contrast(
          ext.mutedText,
          theme.colorScheme.surface,
        ),
        'buttonLabel/primaryStrong': _contrast(
          AppColors.lightOnPrimary,
          AppColors.primaryStrong,
        ),
        'snackContent/snackBg': _contrast(
          AppColors.lightSurface,
          AppColors.foreground,
        ),
        'snackAction/snackBg': _contrast(
          AppColors.accentSurface,
          AppColors.foreground,
        ),
      };
      pairs.forEach((name, ratio) {
        expect(ratio, greaterThanOrEqualTo(4.5), reason: name);
      });
    });

    test('dark theme semantic pairs', () {
      final theme = AppTheme.dark();
      final ext = theme.extension<AppThemeExtension>()!;
      final pairs = <String, double>{
        'accentText/surface': _contrast(
          ext.accentText,
          theme.colorScheme.surface,
        ),
        'accentText/accentSurface': _contrast(
          ext.accentText,
          ext.accentSurface,
        ),
        'onSurface/surface': _contrast(
          theme.colorScheme.onSurface,
          theme.colorScheme.surface,
        ),
        'mutedText/surface': _contrast(
          ext.mutedText,
          theme.colorScheme.surface,
        ),
        'buttonLabel/primaryStrong': _contrast(
          AppColors.darkOnPrimary,
          AppColors.primaryStrong,
        ),
        'snackContent/snackBg': _contrast(
          AppColors.lightSurface,
          AppColors.foreground,
        ),
        'snackAction/snackBg': _contrast(
          AppColors.accentSurface,
          AppColors.foreground,
        ),
      };
      pairs.forEach((name, ratio) {
        expect(ratio, greaterThanOrEqualTo(4.5), reason: name);
      });
    });
  });
}
