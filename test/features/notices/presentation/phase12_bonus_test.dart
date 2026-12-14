import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/presentation/states/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/states/notices_state.dart';
import 'package:notice_101/features/notices/presentation/viewmodels/notices_notifier.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_attachment_chip.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_view.dart';

ProviderContainer _container(FakeNoticeRepository repo) {
  return ProviderContainer(
    overrides: [noticeRepositoryProvider.overrideWith((ref) => repo)],
  );
}

Future<NoticesUiState> _ready(ProviderContainer c) async {
  c.read(noticesProvider);
  await pumpEventQueue();
  return c.read(noticesProvider);
}

/// Lets the serialized save pipeline reach the fake repo. Uses
/// runAsync (real event-loop turn) — pumpEventQueue would wait forever on
/// the pending SnackBar timer inside testWidgets.
Future<void> flushSaves(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await settle(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BF01 category filters (notifier)', () {
    test('category combines with read filter; count stays global', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a', category: NoticeCategory.classes),
        fakeNotice('b', isRead: true, category: NoticeCategory.exams),
        fakeNotice('c', category: NoticeCategory.general),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.setCategory(NoticeCategory.exams);
      var s = c.read(noticesProvider);
      expect(s.selectedCategory, NoticeCategory.exams);
      expect(s.visibleNotices.map((x) => x.id), ['b']);
      expect(s.unreadCount, 2); // global, unaffected by category

      n.setFilter(const FilterUnread());
      n.setCategory(NoticeCategory.classes);
      s = c.read(noticesProvider);
      expect(s.visibleNotices.map((x) => x.id), ['a']);
      expect(s.hasCategoryNotices, isTrue);
    });

    test('category selection survives refresh', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a', category: NoticeCategory.exams),
        fakeNotice('b'),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.setCategory(NoticeCategory.exams);
      await n.refresh();
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.selectedCategory, NoticeCategory.exams);
      expect(s.visibleNotices.map((x) => x.id), ['a']);
      expect(repo.fetchCalls, 2);
    });

    test('markAllRead stays global under an active category', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a', category: NoticeCategory.exams),
        fakeNotice('b', category: NoticeCategory.general),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.setCategory(NoticeCategory.exams);
      n.markAllRead();
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.notices.every((x) => x.isRead), isTrue);
      expect(s.unreadCount, 0);
    });

    test('hasCategoryNotices is false for an absent category', () async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.setCategory(NoticeCategory.exams);
      final s = c.read(noticesProvider);
      expect(s.hasCategoryNotices, isFalse);
      expect(s.visibleNotices, isEmpty);
    });
  });

  group('BF02 swipe read/unread (notifier)', () {
    test(
      'toggleReadStatus marks unread→read optimistically + undo token',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b', isRead: true),
        ]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        final token = n.toggleReadStatus('a');
        expect(token, isNotNull);
        var s = c.read(noticesProvider);
        expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
        expect(s.isPending('a'), isTrue);
        expect(s.undoTokens, hasLength(1));

        await pumpEventQueue();
        s = c.read(noticesProvider);
        expect(s.isPending('a'), isFalse);
        expect(repo.markReadCalls, 1);
        expect(repo.markUnreadCalls, 0);
      },
    );

    test(
      'toggleReadStatus marks read→unread through unread endpoint',
      () async {
        final repo = FakeNoticeRepository([fakeNotice('a', isRead: true)]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        final token = n.toggleReadStatus('a');
        expect(token, isNotNull);
        await pumpEventQueue();
        final s = c.read(noticesProvider);
        expect(s.notices.single.isRead, isFalse);
        expect(s.unreadCount, 1);
        expect(repo.markUnreadCalls, 1);
        expect(repo.markReadCalls, 0);
      },
    );

    test('duplicate gesture while pending is rejected', () async {
      final gate = Completer<Result<Notice>>();
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.readHandler = (_) => gate.future;
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      expect(n.toggleReadStatus('a'), isNotNull);
      expect(n.toggleReadStatus('a'), isNull); // pending → rejected
      gate.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue();
      expect(repo.markReadCalls, 1);
    });

    test('unread failure rolls back and records targetIsRead=false', () async {
      final repo = FakeNoticeRepository([fakeNotice('a', isRead: true)]);
      var fail = true;
      repo.unreadHandler = (_) async => fail
          ? const FailureResult(ServerFailure())
          : Success(fakeNotice('a'));
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.toggleReadStatus('a');
      await pumpEventQueue();
      var s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isTrue); // rolled back
      expect(s.saveFailure?.targetIsRead, isFalse);

      // Retry preserves the unread direction.
      fail = false;
      n.retrySave();
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isFalse);
      expect(repo.markUnreadCalls, 2);
    });

    test('read failure records targetIsRead=true', () async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.readHandler = (_) async => const FailureResult(ServerFailure());
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.toggleReadStatus('a');
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isFalse);
      expect(s.saveFailure?.targetIsRead, isTrue);
    });

    test(
      'undo restores exact previous status via canonical pipeline',
      () async {
        final repo = FakeNoticeRepository([fakeNotice('a')]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        final token = n.toggleReadStatus('a')!;
        await pumpEventQueue();
        n.consumeUndoToken();
        expect(c.read(noticesProvider).notices.single.isRead, isTrue);

        n.undoReadToggle(token);
        await pumpEventQueue();
        final s = c.read(noticesProvider);
        expect(s.notices.single.isRead, isFalse);
        expect(repo.markReadCalls, 1);
        expect(repo.markUnreadCalls, 1);
      },
    );

    test('stale undo token is rejected after a newer mutation', () async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      final token1 = n.toggleReadStatus('a')!; // → read
      await pumpEventQueue();
      final token2 = n.toggleReadStatus('a')!; // → unread
      await pumpEventQueue();
      expect(c.read(noticesProvider).notices.single.isRead, isFalse);

      // token1 expected current=read, actual=unread → stale, no-op.
      n.undoReadToggle(token1);
      await pumpEventQueue();
      var s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isFalse);
      expect(repo.markUnreadCalls, 1); // only the second toggle's op

      // token2 is still valid → restores read.
      n.undoReadToggle(token2);
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isTrue);
    });

    test('undo failure rolls back and retry restores', () async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      var failUnread = true;
      repo.unreadHandler = (_) async => failUnread
          ? const FailureResult(ServerFailure())
          : Success(fakeNotice('a'));
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      final token = n.toggleReadStatus('a')!; // → read
      await pumpEventQueue();
      n.consumeUndoToken();

      n.undoReadToggle(token); // attempts unread — fails
      await pumpEventQueue();
      var s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isTrue); // rolled back to read
      expect(s.saveFailure?.targetIsRead, isFalse);

      failUnread = false;
      n.retrySave();
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.notices.single.isRead, isFalse);
    });

    test(
      'stale GET cannot clobber pending toggle in either direction',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b', isRead: true),
        ]);
        final gates = <String, Completer<Result<Notice>>>{};
        repo.readHandler = (id) {
          final g = Completer<Result<Notice>>();
          gates['r_$id'] = g;
          return g.future;
        };
        repo.unreadHandler = (id) {
          final g = Completer<Result<Notice>>();
          gates['u_$id'] = g;
          return g.future;
        };
        // Server still reports pre-mutation flags (GET raced the POSTs).
        repo.fetchHandler = (_) async =>
            Success([fakeNotice('a'), fakeNotice('b', isRead: true)]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        n.toggleReadStatus('a'); // → read (pending)
        n.toggleReadStatus('b'); // → unread (pending, queued behind 'a')
        unawaited(n.refresh());
        await pumpEventQueue();
        var s = c.read(noticesProvider);
        expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
        expect(s.notices.firstWhere((x) => x.id == 'b').isRead, isFalse);

        gates['r_a']!.complete(Success(fakeNotice('a', isRead: true)));
        await pumpEventQueue();
        gates['u_b']!.complete(Success(fakeNotice('b')));
        await pumpEventQueue();
        s = c.read(noticesProvider);
        expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
        expect(s.notices.firstWhere((x) => x.id == 'b').isRead, isFalse);
        expect(s.pendingOps, isEmpty);
      },
    );

    test(
      'ABA: obsolete undo token cannot revalidate after flag returns',
      () async {
        final repo = FakeNoticeRepository([fakeNotice('a')]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        final t1 = n.toggleReadStatus('a')!; // unread → read (rev 1)
        await pumpEventQueue();
        final t2 = n.toggleReadStatus('a')!; // read → unread (rev 2)
        await pumpEventQueue();
        final t3 = n.toggleReadStatus('a')!; // unread → read (rev 3)
        await pumpEventQueue();
        expect(c.read(noticesProvider).notices.single.isRead, isTrue);

        // t1 and t2 are stale: t1's expectedCurrent (read) matches again, but
        // its revision (1) no longer does — the ABA hole is closed.
        n.undoReadToggle(t1);
        n.undoReadToggle(t2);
        await pumpEventQueue();
        var s = c.read(noticesProvider);
        expect(s.notices.single.isRead, isTrue);
        expect(repo.markUnreadCalls, 1); // only t2's own toggle

        // t3 remains valid → restores unread.
        n.undoReadToggle(t3);
        await pumpEventQueue();
        s = c.read(noticesProvider);
        expect(s.notices.single.isRead, isFalse);
      },
    );

    test(
      'uncertain id racing a newer committed save keeps newer intent',
      () async {
        var failFirst = true;
        final repo = FakeNoticeRepository([fakeNotice('a')]);
        repo.readHandler = (id) async {
          if (failFirst) {
            failFirst = false;
            return const FailureResult(ServerFailure());
          }
          return Success(fakeNotice(id, isRead: true));
        };
        // Reconcile GET returns STALE pre-commit truth for 'a'.
        repo.fetchHandler = (_) async => Success([fakeNotice('a')]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);

        n.toggleReadStatus('a'); // fails → rollback + uncertain
        await pumpEventQueue();
        await pumpEventQueue();
        // Newer mutation commits while reconcile GET is in flight/stale.
        n.toggleReadStatus('a');
        await pumpEventQueue();
        await pumpEventQueue();
        final s = c.read(noticesProvider);
        // The newer committed read must not be clobbered by the stale GET.
        expect(s.notices.single.isRead, isTrue);
      },
    );

    test('uncertain commit reconciles via automatic refresh', () async {
      var committed = false;
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      repo.readHandler = (_) async {
        committed = true; // POST landed server-side; response was lost.
        return const FailureResult(ServerFailure());
      };
      repo.fetchHandler = (_) async =>
          Success([fakeNotice('a', isRead: committed)]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.toggleReadStatus('a');
      await pumpEventQueue();
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      // Reconcile fetch applied server truth — committed read is recovered.
      expect(s.notices.single.isRead, isTrue);
    });
  });

  group('BF01/BF02/BF03 widget tests', () {
    testWidgets('category chips filter the list and combine with Unread', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a', category: NoticeCategory.classes),
        fakeNotice('b', isRead: true, category: NoticeCategory.exams),
        fakeNotice('c', category: NoticeCategory.general),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Exams'));
      await settle(tester);
      expect(find.text('Tb'), findsOneWidget);
      expect(find.text('Ta'), findsNothing);
      expect(find.text('Tc'), findsNothing);

      await tester.tap(find.text('Unread'));
      await settle(tester);
      // 'b' (exams) is read → category-unread-empty state with reset action.
      expect(find.text('No unread notices here'), findsOneWidget);
      await tester.tap(find.text('Show all categories'));
      await settle(tester);
      expect(find.text('Ta'), findsOneWidget);
      expect(find.text('Tc'), findsOneWidget);
    });

    testWidgets('absent category shows category-empty state + reset', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([fakeNotice('a')]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.text('Exams'));
      await settle(tester);
      expect(find.text('No notices in this category'), findsOneWidget);
      await tester.tap(find.text('Show all categories'));
      await settle(tester);
      expect(find.text('Ta'), findsOneWidget);
    });

    testWidgets('swipe toggles read and Undo restores it', (tester) async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      // Swipe 'a' (unread) → read.
      await tester.drag(find.byKey(const ValueKey('a')), const Offset(350, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);

      expect(find.text('Marked as read'), findsOneWidget);
      expect(find.text('New'), findsNothing); // 'a' no longer unread
      await flushSaves(tester);
      expect(repo.markReadCalls, 1);

      await tester.tap(find.text('Undo'));
      await settle(tester);
      await flushSaves(tester);
      expect(repo.markUnreadCalls, 1);
      expect(find.text('New'), findsOneWidget); // 'a' unread again
    });

    testWidgets('swipe on read notice marks it unread', (tester) async {
      final repo = FakeNoticeRepository([fakeNotice('b', isRead: true)]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.drag(find.byKey(const ValueKey('b')), const Offset(-350, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);

      expect(find.text('Marked as unread'), findsOneWidget);
      await flushSaves(tester);
      expect(repo.markUnreadCalls, 1);
    });

    testWidgets('expanded card offers accessible mark read/unread button', (
      tester,
    ) async {
      // 'b' starts read — expanding it triggers no auto-read, so the
      // accessible toggle deterministically offers "Mark as unread".
      final repo = FakeNoticeRepository([fakeNotice('b', isRead: true)]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      await tester.tap(find.byKey(const ValueKey('b')));
      await settle(tester);
      await tester.tap(find.byTooltip('Mark as unread'));
      await settle(tester);
      await flushSaves(tester);
      expect(repo.markUnreadCalls, 1);
      expect(find.text('Marked as unread'), findsOneWidget);
    });

    testWidgets('attachment chip renders only for valid metadata', (
      tester,
    ) async {
      final repo = FakeNoticeRepository([
        fakeNotice(
          'a',
          attachment: const NoticeAttachment(name: 'schedule.pdf', type: 'pdf'),
        ),
        fakeNotice('b'),
      ]);
      await pumpView(tester, repo: repo);
      await settle(tester);

      // Collapsed: no chip visible.
      expect(find.byType(NoticeAttachmentChip), findsNothing);

      await tester.tap(find.byKey(const ValueKey('a')));
      await settle(tester);
      expect(find.byType(NoticeAttachmentChip), findsOneWidget);
      expect(find.text('schedule.pdf'), findsOneWidget);
    });
  });

  group('NoticesUiState derived getters', () {
    test('queues expose oldest entries; unreadCount derives from flags', () {
      final state = NoticesUiState(
        status: NoticesStatus.ready,
        notices: [
          fakeNotice('a', isRead: false),
          fakeNotice('b', isRead: true),
          fakeNotice('c', isRead: false),
        ],
        saveFailures: const [
          SaveFailureInfo.individual('a'),
          SaveFailureInfo.bulk(),
        ],
        undoTokens: const [
          UndoInfo(
            noticeId: 'a',
            restoreIsRead: true,
            expectedCurrent: false,
            revision: 1,
          ),
        ],
      );
      expect(state.saveFailureQueue, hasLength(2));
      expect(state.saveFailure, isA<SaveFailureInfo>());
      expect(state.saveFailure!.isBulk, isFalse);
      expect(state.undoToken!.noticeId, 'a');
      expect(state.undoToken!.revision, 1);
      expect(state.unreadCount, 2);
      expect(state.hasCategoryNotices, isTrue);
      const empty = NoticesUiState();
      expect(empty.saveFailure, isNull);
      expect(empty.undoToken, isNull);
      expect(empty.unreadCount, 0);
    });
  });
}
