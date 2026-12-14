import 'package:material_ui/material_ui.dart';

/// Official assessment palette (Assessment Brief p.1) plus semantic
/// extensions needed by the six UI states. Dark values are project decisions.
abstract final class AppColors {
  // Official palette
  static const Color primary = Color(0xFF0891B2);
  static const Color accentSurface = Color(0xFFE6F6FA);
  static const Color foreground = Color(0xFF0F2530);
  static const Color error = Color(0xFFE5484D);

  /// Darker teal of the same family used where the official primary fails
  /// WCAG AA text contrast on light surfaces (primary on white ≈ 3.7:1).
  /// Phase 11 a11y decision — flagged for Phase 16 review.
  static const Color primaryStrong = Color(0xFF0E7490);

  // Light-theme semantics (project decisions)
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF4F8F9);
  static const Color lightCardBorder = Color(0xFFE2EBEE);
  static const Color lightMutedText = Color(0xFF5B6B72);
  static const Color lightUnreadBadgeBg = Color(0xFFE6F6FA);
  static const Color lightSkeletonBase = Color(0xFFE8EEF0);
  static const Color lightSkeletonHighlight = Color(0xFFF7FAFB);
  static const Color lightErrorSurface = Color(0xFFFDECEC);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);

  // Dark-theme semantics (project decisions — derived, reviewed in Phase 16)
  static const Color darkSurface = Color(0xFF0F2530);
  static const Color darkSurfaceVariant = Color(0xFF1A3441);
  static const Color darkCardBorder = Color(0xFF2A4552);
  static const Color darkMutedText = Color(0xFF9FB4BC);
  static const Color darkAccentSurface = Color(0xFF123A44);

  /// Lighter teal for text accents on dark surfaces — brand primary only
  /// reaches ≈3.0:1 on darkAccentSurface. Phase 11 a11y decision.
  static const Color darkAccentText = Color(0xFF2DD4BF);
  static const Color darkSkeletonBase = Color(0xFF1E3A44);
  static const Color darkSkeletonHighlight = Color(0xFF2A4A56);
  static const Color darkErrorSurface = Color(0xFF3A1D20);
  static const Color darkOnPrimary = Color(0xFFFFFFFF);
}
