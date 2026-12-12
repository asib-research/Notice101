import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/constants/app_constants.dart';

/// Pumps the real app shell: ProviderScope → EasyLocalization → Notice101App.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) {
  return tester.pumpWidget(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: AppConfig.supportedLocales,
        path: AppConfig.translationsPath,
        fallbackLocale: AppConfig.fallbackLocale,
        startLocale: locale,
        child: const Notice101App(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('App foundation', () {
    testWidgets('renders bootstrap surface at the single route', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.pumpAndSettle();

      expect(find.text('Notice board foundation ready'), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('Bangla locale renders localized strings', (tester) async {
      await pumpApp(tester, locale: const Locale('bn'));
      await tester.pumpAndSettle();

      expect(find.text('নোটিস বোর্ড ফাউন্ডেশন প্রস্তুত'), findsOneWidget);
    });
  });

  group('Localization assets', () {
    test('en and bn translation keys are synchronized', () {
      Set<String> keys(String path) {
        final raw = File(path).readAsStringSync();
        return (jsonDecode(raw) as Map<String, dynamic>).keys
            .cast<String>()
            .toSet();
      }

      final en = keys('assets/translations/en.json');
      final bn = keys('assets/translations/bn.json');

      expect(bn, en);
      expect(en, isNotEmpty);
    });
  });
}
