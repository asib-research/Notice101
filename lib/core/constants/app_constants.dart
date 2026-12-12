import 'package:flutter/widgets.dart' show Locale;

/// Application-wide constants that are not theme tokens.
abstract final class AppConfig {
  static const translationsPath = 'assets/translations';
  static const fallbackLocale = Locale('en');
  static const supportedLocales = [Locale('en'), Locale('bn')];
}
