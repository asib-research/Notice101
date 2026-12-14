import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/app/providers/debug_flags_provider.dart';
import 'package:notice_101/features/notices/data/datasources/mock_http_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notices_dataset.dart';
import 'package:notice_101/features/notices/presentation/states/notices_state.dart';
import 'package:notice_101/features/notices/presentation/viewmodels/notices_notifier.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/file_sync_asset_loader.dart';

/// Pumps the real app shell: ProviderScope → EasyLocalization → Notice101App.
/// SharedPreferences is mocked empty so hydration runs the first-launch path.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues({});
  // Prime the asset cache: the platform 'flutter/assets' reply is only
  // delivered reliably on the first mount in a testWidgets isolate; later
  // mounts leave rootBundle.loadString pending. Loading once here (real
  // event loop) warms CachingAssetBundle so provider hydration resolves.
  await tester.runAsync(() => rootBundle.loadString(NoticesDataset.assetPath));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // connectivity_plus has no engine implementation under flutter_test —
        // its platform call hangs forever. Rebuild the mock adapter at the
        // same composition boundary with an always-online probe; hydration,
        // dataset, store, and the real 5s GET delay are all preserved.
        mockHttpAdapterProvider.overrideWith((ref) async {
          final controls = ref.watch(mockDebugControlsProvider);
          final boot = await ref.watch(noticeBootstrapProvider.future);
          final store = await ref.watch(readStateStoreProvider.future);
          return MockHttpAdapter(
            notices: boot.notices,
            persistedReadIds: boot.readIds,
            store: store,
            isOnline: () => true,
            debugControls: controls,
          );
        }),
      ],
      child: EasyLocalization(
        supportedLocales: AppConfig.supportedLocales,
        path: AppConfig.translationsPath,
        fallbackLocale: AppConfig.fallbackLocale,
        startLocale: locale,
        assetLoader: const FileSyncAssetLoader(),
        child: const Notice101App(),
      ),
    ),
  );
}

/// Flushes the async provider chain (prefs → hydration → adapter → repo →
/// fetch), then advances past the mock GET delay and settles.
/// NOTE: pumpEventQueue is avoided inside testWidgets — the pending fake
/// GET-delay timer would keep it waiting forever.
Future<void> pumpThroughMockDelay(WidgetTester tester) async {
  // The bundled dataset (rootBundle) completes on the REAL event loop —
  // runAsync gives it a turn inside FakeAsync tests.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await flushFrames(tester);
  // Advance past the 5s GET delay, then keep flushing until the notifier
  // reports a terminal state — the delay timer may only arm after several
  // provider-chain hops, and each hop can need a real event-loop turn
  // (rootBundle / platform channels don't run inside FakeAsync).
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(seconds: 6));
    await flushFrames(tester, 20);
    final status = _noticesStatus(tester);
    if (status == NoticesStatus.ready || status == NoticesStatus.error) {
      return;
    }
  }
}

NoticesStatus? _noticesStatus(WidgetTester tester) {
  final scaffold = find.byType(Scaffold);
  if (scaffold.evaluate().isEmpty) return null;
  final ctx = tester.element(scaffold.first);
  return ProviderScope.containerOf(
    ctx,
    listen: false,
  ).read(noticesProvider).status;
}

/// Lets microtask-based provider futures and real asset IO complete.
Future<void> flushFrames(WidgetTester tester, [int times = 8]) async {
  for (var i = 0; i < times; i++) {
    // Non-zero duration elapses fake time so Timer.run-scheduled provider
    // callbacks (e.g. the notifier's deferred initial fetch) actually run.
    await tester.pump(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('App shell', () {
    testWidgets('renders Notices heading and skeleton during initial load', (
      tester,
    ) async {
      await pumpApp(tester);
      // Let the provider chain reach the in-flight 5s GET.
      await flushFrames(tester);

      expect(find.text('Notices'), findsOneWidget);
      expect(find.byType(NoticeListSkeleton), findsOneWidget);

      await pumpThroughMockDelay(tester);
      // After the delay the real dataset renders.
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread'), findsOneWidget);
    });

    testWidgets('Bangla locale renders localized notices UI', (tester) async {
      await pumpApp(tester, locale: const Locale('bn'));
      await pumpThroughMockDelay(tester);

      expect(find.text('নোটিসসমূহ'), findsOneWidget);
      // n_001 Bangla title from the dataset.
      expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    });

    test('read-state store key is registered for hydration', () {
      expect(SharedPreferencesReadStateStore.storageKey, isNotEmpty);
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
