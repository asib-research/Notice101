import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/providers/theme_mode_provider.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_skeleton.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void useSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  group('theme switching', () {
    testWidgets('preferences menu switches system/light/dark', (tester) async {
      final container = await pumpView(tester);
      await settle(tester);
      Brightness brightness() =>
          Theme.of(tester.element(find.text('Notices'))).brightness;

      expect(brightness(), Brightness.light);
      expect(container.read(appThemeModeProvider), ThemeMode.system);

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.dark);
      expect(container.read(appThemeModeProvider), ThemeMode.dark);

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(brightness(), Brightness.light);
      expect(container.read(appThemeModeProvider), ThemeMode.light);

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(find.text('System default'));
      await tester.pumpAndSettle();
      expect(container.read(appThemeModeProvider), ThemeMode.system);
      expect(brightness(), Brightness.light); // test binding is light
    });
  });

  group('language switching & state preservation', () {
    testWidgets('menu switches EN<->BN without refetch or state loss', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);
      expect(repo.fetchCalls, 1);

      // Switch to Unread first, then expand + mark read — the expanded
      // read notice is retained under Unread via temporarilyVisibleIds.
      await tester.tap(find.text('Unread'));
      await settle(tester);
      await tester.tap(find.text('Ta'));
      await settle(tester);
      expect(repo.markReadCalls, 1);

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();

      // All chrome localized; notice state preserved.
      expect(find.text('নোটিসসমূহ'), findsOneWidget);
      expect(find.text('সব'), findsOneWidget);
      expect(find.text('Ba'), findsOneWidget); // expanded body retained
      expect(find.text('Ta'), findsOneWidget); // temp-visible under Unread
      expect(repo.fetchCalls, 1); // locale switch never refetches
      expect(repo.markReadCalls, 1);

      // Switch back to English — still expanded, still no refetch.
      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('Ba'), findsOneWidget);
      expect(repo.fetchCalls, 1);
    });
  });

  group('semantics', () {
    testWidgets('skeleton announces loading; card composes its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final gate = Completer<Result<List<Notice>>>();
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.fetchHandler = (_) => gate.future;
      await pumpView(tester, repo: repo);
      await flushFrames(tester);

      expect(find.byType(NoticeListSkeleton), findsOneWidget);
      expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);

      gate.complete(Success([fakeNotice('a')]));
      await settle(tester);

      // Composed card label: title + spoken metadata + read status.
      expect(find.bySemanticsLabel(RegExp('Ta.*Unread')), findsOneWidget);
      // Header text is excluded — no redundant 'New'/'General' nodes.
      expect(find.bySemanticsLabel('New'), findsNothing);
      // Unread badge announces the count, not a bare digit.
      expect(find.bySemanticsLabel(RegExp('1 unread notices')), findsOneWidget);
      handle.dispose();
    });
  });

  group('responsive layout', () {
    testWidgets('small phone renders without overflow', (tester) async {
      useSurface(tester, const Size(360, 640));
      await pumpView(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Notices'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
    });

    testWidgets('tablet renders without overflow', (tester) async {
      useSurface(tester, const Size(800, 1280));
      await pumpView(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Notices'), findsOneWidget);
    });

    testWidgets('landscape phone renders without overflow', (tester) async {
      useSurface(tester, const Size(740, 360));
      await pumpView(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Notices'), findsOneWidget);
    });

    testWidgets('large text scaling renders without overflow', (tester) async {
      useSurface(tester, const Size(360, 640));
      await pumpView(tester, textScale: 1.5);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Notices'), findsOneWidget);
    });

    testWidgets('long Bangla content wraps without overflow', (tester) async {
      useSurface(tester, const Size(360, 640));
      final longBn =
          'এই নোটিশটি শিক্ষার্থীদের জন্য খুবই গুরুত্বপূর্ণ একাডেমিক আপডেট '
          'এই নোটিশটি শিক্ষার্থীদের জন্য খুবই গুরুত্বপূর্ণ একাডেমিক আপডেট';
      final longBody = List.filled(
        12,
        'এই অংশটি ইচ্ছাকৃতভাবে দীর্ঘ করা হয়েছে যাতে টেক্সট র‍্যাপিং '
        'এবং লম্বা কনটেন্টের জন্য কোনো রেন্ডারফ্লেক্স ওভারফ্লো না হয় '
        'এবং carnate body text lorem ipsum dolor sit amet consectetur',
      ).join(' ');
      final notice = Notice(
        id: 'long',
        category: NoticeCategory.exams,
        titleEn: 'Exam schedule update for all students this semester',
        titleBn: longBn,
        bodyEn: 'Body text. ' * 40,
        bodyBn: longBody,
        publishedAt: '10:00:00',
        isRead: false,
      );
      await pumpView(
        tester,
        repo: FakeNoticeRepository([notice]),
        locale: const Locale('bn'),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(NoticeCard));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('র‍্যাপিং'), findsWidgets);
    });
  });
}
