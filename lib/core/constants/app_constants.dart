import 'package:flutter/widgets.dart' show Locale;

abstract final class AppConfig {
  static const translationsPath = 'assets/translations';
  static const fallbackLocale = Locale('en');
  static const supportedLocales = [Locale('en'), Locale('bn')];
}
