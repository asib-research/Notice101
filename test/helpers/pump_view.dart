import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/app/providers/theme_mode_provider.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/presentation/views/notices_view.dart';

import 'fake_notice_repository.dart';
import 'file_sync_asset_loader.dart';

/// Shared harness for widget tests: primes the asset cache (second-mount
/// rootBundle workaround), wires EasyLocalization + both themes, and lets
/// the theme-mode provider drive [MaterialApp.themeMode]. Returns the
/// [ProviderContainer] so tests can read provider-owned objects.
Future<ProviderContainer> pumpView(
  WidgetTester tester, {
  FakeNoticeRepository? repo,
  Locale locale = const Locale('en'),
  double? textScale,
}) async {
  final container = ProviderContainer(
    overrides: [
      noticeRepositoryProvider.overrideWith(
        (ref) => repo ?? FakeNoticeRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: EasyLocalization(
        supportedLocales: AppConfig.supportedLocales,
        path: AppConfig.translationsPath,
        fallbackLocale: AppConfig.fallbackLocale,
        startLocale: locale,
        assetLoader: const FileSyncAssetLoader(),
        child: Builder(
          builder: (context) => Consumer(
            builder: (context, ref, _) => MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: ref.watch(appThemeModeProvider),
              localizationsDelegates: [
                ...context.localizationDelegates,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              builder: textScale == null
                  ? null
                  : (context, child) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: TextScaler.linear(textScale)),
                      child: child!,
                    ),
              home: const NoticesView(),
            ),
          ),
        ),
      ),
    ),
  );
  await flushFrames(tester);
  return container;
}

/// Lets microtask-based provider futures and Timer.run-scheduled callbacks
/// (e.g. the notifier's deferred initial fetch) complete.
Future<void> flushFrames(WidgetTester tester, [int times = 8]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

/// Lets the initial fetch (immediate fake) complete and the frame settle.
Future<void> settle(WidgetTester tester) async {
  await flushFrames(tester);
  await tester.pump();
}
