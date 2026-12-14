import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_text_theme.dart';

/// Builds the app's light and dark [ThemeData] from centralized tokens.
abstract final class AppTheme {
  static ThemeData light() => _build(
    brightness: Brightness.light,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.lightOnPrimary,
      secondary: AppColors.primary,
      onSecondary: AppColors.lightOnPrimary,
      error: AppColors.error,
      onError: AppColors.lightOnPrimary,
      surface: AppColors.lightSurface,
      onSurface: AppColors.foreground,
      surfaceContainerHighest: AppColors.lightSurfaceVariant,
      outline: AppColors.lightCardBorder,
    ),
    scaffoldBackground: AppColors.lightSurface,
    cardBorder: AppColors.lightCardBorder,
    mutedText: AppColors.lightMutedText,
    accentSurface: AppColors.accentSurface,
    accentText: AppColors.primaryStrong,
    skeletonBase: AppColors.lightSkeletonBase,
    skeletonHighlight: AppColors.lightSkeletonHighlight,
    errorSurface: AppColors.lightErrorSurface,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.darkOnPrimary,
      secondary: AppColors.primary,
      onSecondary: AppColors.darkOnPrimary,
      error: AppColors.error,
      onError: AppColors.darkOnPrimary,
      surface: AppColors.darkSurface,
      onSurface: AppColors.lightSurface,
      surfaceContainerHighest: AppColors.darkSurfaceVariant,
      outline: AppColors.darkCardBorder,
    ),
    scaffoldBackground: AppColors.darkSurface,
    cardBorder: AppColors.darkCardBorder,
    mutedText: AppColors.darkMutedText,
    accentSurface: AppColors.darkAccentSurface,
    accentText: AppColors.darkAccentText,
    skeletonBase: AppColors.darkSkeletonBase,
    skeletonHighlight: AppColors.darkSkeletonHighlight,
    errorSurface: AppColors.darkErrorSurface,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardBorder,
    required Color mutedText,
    required Color accentSurface,
    required Color accentText,
    required Color skeletonBase,
    required Color skeletonHighlight,
    required Color errorSurface,
  }) {
    final textTheme = AppTextTheme.build(colorScheme.onSurface, mutedText);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colorScheme.outline),
        // Selected = accent-surface fill + primary border + accent text:
        // filled-primary with any text color fails WCAG AA (≈3.7:1 max),
        // so teal identity is carried by surface/border/text tokens.
        selectedColor: accentSurface,
        labelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: accentText),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.foreground,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.lightSurface,
        ),
        actionTextColor: AppColors.accentSurface,
        shape: shape,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: accentText),
      ),
      dividerTheme: DividerThemeData(color: cardBorder, thickness: 1, space: 1),
      extensions: [
        AppThemeExtension(
          cardBorder: cardBorder,
          mutedText: mutedText,
          accentSurface: accentSurface,
          accentText: accentText,
          skeletonBase: skeletonBase,
          skeletonHighlight: skeletonHighlight,
          errorSurface: errorSurface,
        ),
      ],
    );
  }
}

/// Semantic colors that don't map onto [ColorScheme] (skeletons, card borders,
/// accent surfaces). Access via `Theme.of(context).extension<AppThemeExtension>()`.
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.cardBorder,
    required this.mutedText,
    required this.accentSurface,
    required this.accentText,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.errorSurface,
  });

  final Color cardBorder;
  final Color mutedText;
  final Color accentSurface;

  /// Teal text/icon accent that meets WCAG AA on this theme's surfaces —
  /// the brand [AppColors.primary] alone only reaches ≈3.7:1 on light and
  /// ≈3.0:1 on dark accent surfaces.
  final Color accentText;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color errorSurface;

  @override
  AppThemeExtension copyWith({
    Color? cardBorder,
    Color? mutedText,
    Color? accentSurface,
    Color? accentText,
    Color? skeletonBase,
    Color? skeletonHighlight,
    Color? errorSurface,
  }) {
    return AppThemeExtension(
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      accentSurface: accentSurface ?? this.accentSurface,
      accentText: accentText ?? this.accentText,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
      errorSurface: errorSurface ?? this.errorSurface,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
    );
  }
}
