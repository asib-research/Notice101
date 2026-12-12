/// 4pt-grid spacing, radii, icon sizes, and layout constraints.
/// All widget spacing/sizing must reference these tokens — no raw literals.
abstract final class AppSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

abstract final class AppIconSizes {
  static const double sm = 18;
  static const double md = 24;
  static const double lg = 48;
  static const double categoryBadge = 44;
}

abstract final class AppLayout {
  /// Content is centered and capped at this width on tablets/landscape.
  static const double maxContentWidth = 680;

  /// Horizontal screen padding on compact widths.
  static const double screenPadding = AppSpace.md;

  /// Vertical gap between stacked notice cards.
  static const double cardGap = AppSpace.sm;
}
