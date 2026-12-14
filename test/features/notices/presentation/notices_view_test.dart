import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/providers/debug_flags_provider.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_skeleton.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loading & populated states', () {
    testWidgets('shows skeletons while the initial fetch is in flight', (
      tester,
    ) async {
      final gate = Completer<Result<List<Notice>>>();
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.fetchHandler = (_) => gate.future;
      await pumpView(tester, repo: repo);

      expect(find.text('Notices'), findsOneWidget);
      expect(find.byType(NoticeListSkeleton), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);

      gate.complete(Success([fakeNotice('a')]));
      await settle(tester);
      expect(find.byType(NoticeListSkeleton), findsNothing);
      expect(find.text('Ta'), findsWidgets); // fakeNotice titleEn 'Ta'
    });

    testWidgets('renders populated list with metadata and New markers', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      expect(find.text('Ta'), findsOneWidget);
      expect(find.text('Tb'), findsOneWidget);
      expect(find.text('New'), findsOneWidget); // only 'a' is unread
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread'), findsOneWidget);
    });

    testWidgets('empty dataset shows empty state, not caught-up', (
      tester,
    ) async {
      await pumpView(tester, repo: FakeNoticeRepository([]));
      await settle(tester);

      expect(find.text("No notices yet"), findsOneWidget);
      expect(find.text("You're all caught up"), findsNothing);
    });

    testWidgets('initial error shows error state; Retry recovers', (
      tester,
    ) async {
      var fail = true;
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.fetchHandler = (_) async => fail
          ? const FailureResult(NetworkFailure())
          : Success([fakeNotice('a')]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      expect(find.text("Couldn't load notices"), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(find.text('Ta'), findsOneWidget);
    });
  });

  group('filtering & expansion', () {
    testWidgets('Unread filter shows only unread with badge count', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
        fakeNotice('c'),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Unread'));
      await settle(tester);

      expect(find.text('Ta'), findsOneWidget);
      expect(find.text('Tc'), findsOneWidget);
      expect(find.text('Tb'), findsNothing);
      // Unread badge shows 2.
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('tapping unread expands in place and removes New marker', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Ta'));
      await settle(tester);

      expect(find.text('Ba'), findsOneWidget); // expanded body
      expect(find.text('New'), findsNothing);
      expect(repo.markReadCalls, 1);
    });

    testWidgets('tapping read notice expands without a save', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('a', isRead: true)]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Ta'));
      await settle(tester);

      expect(find.text('Ba'), findsOneWidget);
      expect(repo.markReadCalls, 0);
    });

    testWidgets('rapid repeated taps do not duplicate saves', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Ta'));
      await tester.tap(find.text('Ta'), warnIfMissed: false);
      await tester.tap(find.text('Ta'), warnIfMissed: false);
      await settle(tester);

      expect(repo.markReadCalls, lessThanOrEqualTo(1));
    });
  });

  group('save failure & retry', () {
    testWidgets('individual failure shows snackbar; Retry succeeds', (
      tester,
    ) async {
      var fail = true;
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.readHandler = (id) async => fail
          ? const FailureResult(ServerFailure())
          : Success(fakeNotice(id, isRead: true));
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Ta'));
      await settle(tester);
      // Rolled back → unread marker restored, body still readable.
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Ba'), findsOneWidget);
      expect(find.text("Couldn't mark the notice as read"), findsOneWidget);

      fail = false;
      // Let the snackbar finish its entrance animation before tapping.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.text('Retry'));
      await settle(tester);
      expect(find.text('New'), findsNothing);
      expect(repo.markReadCalls, 2);
    });

    testWidgets('bulk read marks all; failure rolls back with snackbar', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b'),
        fakeNotice('c', isRead: true),
      ]);
      repo.bulkHandler = () async => const FailureResult(ServerFailure());
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Mark all read'));
      await settle(tester);

      expect(find.text('New'), findsNWidgets(2)); // rolled back
      expect(find.text("Couldn't mark all notices as read"), findsOneWidget);
    });

    testWidgets('caught-up state under Unread when nothing is unread', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([fakeNotice('a', isRead: true)]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Unread'));
      await settle(tester);

      expect(find.text("You're all caught up"), findsOneWidget);
      expect(find.text('Ta'), findsNothing);
    });

    testWidgets('expanded read notice stays visible under Unread until '
        'collapsed', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Unread'));
      await settle(tester);
      await tester.tap(find.text('Ta'));
      await settle(tester);

      // Still listed under Unread despite being read now.
      expect(find.text('Ta'), findsOneWidget);
      expect(find.text('Ba'), findsOneWidget);

      // Collapsing removes it from the Unread list.
      await tester.tap(find.text('Ta'));
      await settle(tester);
      expect(find.text('Ta'), findsNothing);
      expect(find.text("You're all caught up"), findsOneWidget);
    });
  });

  group('refresh & debug controls', () {
    testWidgets('pull-to-refresh refetches', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      await pumpView(tester, repo: repo);
      await settle(tester);
      expect(repo.fetchCalls, 1);

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      // RefreshIndicator arms → shows → invokes onRefresh over ~1s of
      // indicator animation; give it real fake-time to complete.
      await tester.pump(const Duration(seconds: 1));
      await settle(tester);
      expect(repo.fetchCalls, greaterThan(1));
    });

    testWidgets('debug controls sheet toggles mock failure flags', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      final container = await pumpView(tester, repo: repo);
      await settle(tester);

      final controls = container.read(mockDebugControlsProvider);
      // Debug button exists in debug builds (tests run in debug).
      await tester.tap(find.byIcon(Icons.science_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Fail next load once'));
      await tester.pumpAndSettle();
      expect(controls.failNextLoad, isTrue);

      // Restore button may sit below the sheet's fold on small surfaces.
      await tester.ensureVisible(find.text('Restore normal behavior'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore normal behavior'));
      await tester.pumpAndSettle();
      expect(controls.failNextLoad, isFalse);
    });
  });

  group('localization', () {
    testWidgets('Bangla locale renders Bangla notice content', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      await pumpView(tester, repo: repo, locale: const Locale('bn'));
      await settle(tester);

      expect(find.text('নতুন'), findsOneWidget); // "New" marker in bn
      // Category renders inside the combined "time • category" metadata.
      expect(find.textContaining('• সাধারণ'), findsOneWidget);
    });
  });
}
