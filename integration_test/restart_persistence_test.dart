import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/bootstrap.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/presentation/viewmodels/notices_notifier.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Restart-persistence verification (FR10, Phase 12 bidirectional).
///
/// `flutter test` reinstalls the app with clean data on EVERY invocation,
/// so two separate runs cannot share persisted state (verified: a marker
/// written by one run is absent in the next). Both halves therefore live
/// in ONE invocation:
///
///   1. seed — real composition marks every notice read; persist-before-
///      publish commits the full set to SharedPreferences.
///   2. restart — a brand-new ProviderContainer + widget tree forces
///      complete provider/runtime recreation; hydration must seed read
///      state from disk, proving committed state survives runtime restart.
///
/// Limitation (documented in docs/TESTING.md): both halves share the OS
/// process — the SharedPreferences singleton survives — but every
/// application provider, the mock runtime, and the widget tree are
/// recreated, which is the full restart surface for read-state purposes.
/// A literal OS-process kill remains a manual-verification item.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> pumpRealApp(WidgetTester tester) async {
    await bootstrap();
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: EasyLocalization(
          supportedLocales: AppConfig.supportedLocales,
          path: AppConfig.translationsPath,
          fallbackLocale: AppConfig.fallbackLocale,
          child: const Notice101App(),
        ),
      ),
    );
    await tester.pump();
    // Real ~5s GET delay + hydration on a slow device.
    await Future<void>.delayed(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('seed: committed read state reaches disk', (tester) async {
    final container = await pumpRealApp(tester);
    expect(find.text('Class rescheduled'), findsOneWidget);

    container.read(noticesProvider.notifier).markAllRead();
    // Real ~500ms POST delay + persist-before-publish.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SharedPreferencesReadStateStore.storageKey);
    expect(raw, isNotNull);
    final ids = (jsonDecode(raw!) as Map)['read_ids'] as List<dynamic>;
    expect(ids, containsAll(['n_001', 'n_002', 'n_003']));
  }, timeout: const Timeout.factor(3));

  testWidgets('restart: hydrated runtime restores read state', (tester) async {
    // Entirely new ProviderContainer + widget tree — every provider, the
    // mock adapter, and hydration state are recreated from disk.
    await pumpRealApp(tester);

    expect(find.text('Class rescheduled'), findsOneWidget);
    final card = find.ancestor(
      of: find.text('Class rescheduled'),
      matching: find.byType(NoticeCard),
    );
    expect(find.descendant(of: card, matching: find.text('New')), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SharedPreferencesReadStateStore.storageKey);
    expect(raw, isNotNull);
    final ids = (jsonDecode(raw!) as Map)['read_ids'] as List<dynamic>;
    expect(ids, contains('n_001'));
  }, timeout: const Timeout.factor(3));
}
