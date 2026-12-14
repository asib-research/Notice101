import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/app/providers/debug_flags_provider.dart';
import 'package:notice_101/core/errors/failures.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/core/storage/read_state_store.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

import '../../../helpers/fake_notice_repository.dart';

import 'package:notice_101/features/notices/presentation/states/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/states/notices_state.dart';
import 'package:notice_101/features/notices/presentation/viewmodels/notices_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer _container(FakeNoticeRepository repo) {
  return ProviderContainer(
    overrides: [noticeRepositoryProvider.overrideWith((ref) => repo)],
  );
}

Future<NoticesUiState> _ready(ProviderContainer c) async {
  // Trigger build + scheduled initial fetch, then flush microtasks.
  c.read(noticesProvider);
  await pumpEventQueue();
  return c.read(noticesProvider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('provider composition (real chain)', () {
    test('hydration seeds adapter read state before first fetch', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesReadStateStore.storageKey: jsonEncode({
          // BF02: the persisted set is the COMPLETE effective read set —
          // it already contains every dataset-read id.
          'read_ids': [
            'n_001',
            'n_002',
            'n_004',
            'n_005',
            'n_007',
            'n_009',
            'n_011',
            'n_012',
            'ghost_id',
          ],
        }),
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final adapter = await container.read(mockHttpAdapterProvider.future);
      // Stored set is authoritative: 7 dataset-read ids + 'n_001';
      // 'ghost_id' reconciled away at bootstrap.
      expect(adapter.committedReadIds, contains('n_001'));
      expect(adapter.committedReadIds, isNot(contains('ghost_id')));
      expect(adapter.committedReadIds, hasLength(8));
    });

    test('debug controls provider is the adapter instance', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final adapter = await container.read(mockHttpAdapterProvider.future);
      expect(
        identical(
          container.read(mockDebugControlsProvider),
          adapter.debugControls,
        ),
        isTrue,
      );
    });
  });

  group('initial load & refresh', () {
    test('loading → ready with notices and derived counts', () async {
      final repo = FakeNoticeRepository();
      final c = _container(repo);
      addTearDown(c.dispose);
      c.read(noticesProvider);
      expect(c.read(noticesProvider).status, NoticesStatus.loading);
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.status, NoticesStatus.ready);
      expect(s.hasLoaded, isTrue);
      expect(s.notices, hasLength(3));
      expect(s.unreadCount, 2);
      expect(repo.fetchCalls, 1);
    });

    test('empty dataset → isDatasetEmpty, not caught-up', () async {
      final repo = FakeNoticeRepository([]);
      final c = _container(repo);
      addTearDown(c.dispose);
      final s = await _ready(c);
      expect(s.isDatasetEmpty, isTrue);
      expect(s.isCaughtUp, isFalse);
    });

    test(
      'fetch failure → error state + typed failure; retry recovers',
      () async {
        final repo = FakeNoticeRepository();
        var fail = true;
        repo.fetchHandler = (_) async => fail
            ? const FailureResult(NetworkFailure())
            : Success([fakeNotice('x')]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        var s = c.read(noticesProvider);
        expect(s.status, NoticesStatus.error);
        expect(s.loadFailure, isA<NetworkFailure>());

        fail = false;
        c.read(noticesProvider.notifier).retryLoad();
        await pumpEventQueue();
        s = c.read(noticesProvider);
        expect(s.status, NoticesStatus.ready);
        expect(s.notices.single.id, 'x');
      },
    );

    test('refresh keeps data on failure and surfaces loadFailure', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);

      repo.fetchHandler = (_) async =>
          const FailureResult(NetworkFailure(message: 'offline'));
      await c.read(noticesProvider.notifier).refresh();
      final s = c.read(noticesProvider);
      expect(s.status, NoticesStatus.ready);
      expect(s.notices, hasLength(2));
      expect(s.loadFailure, isA<NetworkFailure>());
    });
  });

  group('filtering & unread count', () {
    test('Unread filter derives visible list; count stays reactive', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
        fakeNotice('c'),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.setFilter(const FilterUnread());
      var s = c.read(noticesProvider);
      expect(s.visibleNotices.map((x) => x.id), ['a', 'c']);
      expect(c.read(unreadCountProvider), 2);

      n.setFilter(const FilterAll());
      s = c.read(noticesProvider);
      expect(s.visibleNotices, hasLength(3));
    });
  });

  group('expansion & optimistic individual read', () {
    test('expanding a read notice does not save', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      c.read(noticesProvider.notifier).toggleExpanded('b');
      await pumpEventQueue();
      expect(c.read(noticesProvider).expandedIds, {'b'});
      expect(repo.markReadCalls, 0);
    });

    test(
      'expanding unread optimistically reads + retains under Unread',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b', isRead: true),
          fakeNotice('c'),
        ]);
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);
        n.setFilter(const FilterUnread());
        n.toggleExpanded('a');
        await pumpEventQueue();

        final s = c.read(noticesProvider);
        expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
        expect(s.unreadCount, 1);
        expect(s.temporarilyVisibleIds, {'a'});
        // Still visible in Unread list despite being read.
        expect(s.visibleNotices.map((x) => x.id), contains('a'));
        expect(s.isCaughtUp, isFalse);
        expect(repo.markReadCalls, 1);
      },
    );

    test('collapsing removes temporary visibility', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.setFilter(const FilterUnread());
      n.toggleExpanded('a');
      await pumpEventQueue();
      n.toggleExpanded('a'); // collapse
      final s = c.read(noticesProvider);
      expect(s.visibleNotices, isEmpty);
      expect(s.isCaughtUp, isTrue);
    });

    test('leaving Unread filter clears temporary visibility', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.setFilter(const FilterUnread());
      n.toggleExpanded('a');
      await pumpEventQueue();
      n.setFilter(const FilterAll());
      expect(c.read(noticesProvider).temporarilyVisibleIds, isEmpty);
    });

    test(
      'failed save restores unread + count, keeps expansion, sets Retry',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b', isRead: true),
        ]);
        repo.readHandler = (id) async =>
            const FailureResult(ServerFailure(message: 'x'));
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);
        n.toggleExpanded('a');
        await pumpEventQueue();

        final s = c.read(noticesProvider);
        expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isFalse);
        expect(s.unreadCount, 1);
        expect(s.expandedIds, {'a'}); // content stays readable
        expect(s.pendingOps, isEmpty);
        expect(s.saveFailure, isA<SaveFailureInfo>());
        expect(s.saveFailure!.noticeId, 'a');
      },
    );

    test('individual retry re-attempts and succeeds', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      var fail = true;
      repo.readHandler = (id) async => fail
          ? const FailureResult(ServerFailure())
          : Success(fakeNotice(id, isRead: true));
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      await pumpEventQueue();
      expect(c.read(noticesProvider).saveFailure, isNotNull);

      fail = false;
      n.retrySave();
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.notices.first.isRead, isTrue);
      expect(s.saveFailure, isNull);
      expect(repo.markReadCalls, 2);
    });

    test('consumeSaveFailure clears the one-time effect once', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      repo.readHandler = (id) async => const FailureResult(ServerFailure());
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      await pumpEventQueue();
      n.consumeSaveFailure();
      expect(c.read(noticesProvider).saveFailure, isNull);
      n.consumeSaveFailure(); // idempotent
      expect(c.read(noticesProvider).saveFailure, isNull);
    });
  });

  group('bulk mark all read', () {
    test('optimistic bulk read + success', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
        fakeNotice('c'),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.markAllRead();
      var s = c.read(noticesProvider);
      expect(s.unreadCount, 0);
      expect(s.pendingOps, contains('bulk'));
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.pendingOps, isEmpty);
      expect(s.saveFailure, isNull);
      expect(repo.markAllCalls, 1);
      expect(s.canMarkAllRead, isFalse);
    });

    test('bulk failure rolls back only affected (unread) ids', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
        fakeNotice('c'),
      ]);
      repo.bulkHandler = () async =>
          const FailureResult(ServerFailure(message: 'x'));
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      c.read(noticesProvider.notifier).markAllRead();
      await pumpEventQueue();
      final s = c.read(noticesProvider);
      expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isFalse);
      expect(s.notices.firstWhere((x) => x.id == 'c').isRead, isFalse);
      expect(s.notices.firstWhere((x) => x.id == 'b').isRead, isTrue);
      expect(s.unreadCount, 2);
      expect(s.saveFailure?.isBulk, isTrue);
    });

    test('bulk retry re-attempts', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      var fail = true;
      repo.bulkHandler = () async =>
          fail ? const FailureResult(NetworkFailure()) : const Success(1);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.markAllRead();
      await pumpEventQueue();
      fail = false;
      n.retrySave();
      await pumpEventQueue();
      expect(c.read(noticesProvider).unreadCount, 0);
      expect(repo.markAllCalls, 2);
    });

    test('markAllRead with nothing unread is a no-op', () async {
      final repo = FakeNoticeRepository([fakeNotice('a', isRead: true)]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      c.read(noticesProvider.notifier).markAllRead();
      await pumpEventQueue();
      expect(repo.markAllCalls, 0);
    });
  });

  group('concurrency', () {
    test('duplicate individual saves are prevented', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final gate = Completer<Result<Notice>>();
      repo.readHandler = (id) => gate.future;
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      // Second attempt while pending → collapses instead of re-saving.
      n.toggleExpanded('a');
      n.toggleExpanded('a');
      await pumpEventQueue();
      expect(repo.markReadCalls, 1);
      gate.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue();
    });

    test('concurrent independent saves both complete', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b'),
        fakeNotice('c', isRead: true),
      ]);
      final gates = <String, Completer<Result<Notice>>>{};
      repo.readHandler = (id) {
        final g = Completer<Result<Notice>>();
        gates[id] = g;
        return g.future;
      };
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      n.toggleExpanded('b');
      await pumpEventQueue(); // op 'a' reaches the repo; 'b' stays queued
      var s = c.read(noticesProvider);
      expect(s.pendingOps, containsAll(['op:a', 'op:b']));
      expect(s.unreadCount, 0);

      // Ops are serialized: 'b' only reaches the repository after 'a' settles.
      gates['a']!.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue();
      gates['b']!.complete(Success(fakeNotice('b', isRead: true)));
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.pendingOps, isEmpty);
      expect(s.notices.every((x) => x.isRead), isTrue);
    });

    test('bulk failure does not clobber committed individual save', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b'),
        fakeNotice('c', isRead: true),
      ]);
      final readGate = Completer<Result<Notice>>();
      final bulkGate = Completer<Result<int>>();
      var readDone = false;
      repo.readHandler = (id) {
        if (!readDone) {
          readDone = true;
          return readGate.future;
        }
        return Future.value(Success(fakeNotice(id, isRead: true)));
      };
      repo.bulkHandler = () => bulkGate.future;
      // The reconcile fetch after the bulk failure sees post-commit truth:
      // 'a' was committed by its individual save, 'b' was not (bulk failed).
      repo.fetchHandler = (_) async => Success([
        fakeNotice('a', isRead: true),
        fakeNotice('b'),
        fakeNotice('c', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);

      n.toggleExpanded('a'); // individual pending on 'a'
      n.markAllRead(); // bulk queued behind it
      readGate.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue();
      bulkGate.complete(const FailureResult(ServerFailure()));
      await pumpEventQueue();

      final s = c.read(noticesProvider);
      // 'a' committed via individual save — bulk rollback must not restore it.
      expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
      expect(s.notices.firstWhere((x) => x.id == 'b').isRead, isFalse);
      expect(s.unreadCount, 1);
    });

    test('refresh during pending save preserves optimistic flag', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final readGate = Completer<Result<Notice>>();
      repo.readHandler = (id) => readGate.future;
      // Server still reports 'a' as unread (GET raced the POST).
      repo.fetchHandler = (_) async =>
          Success([fakeNotice('a'), fakeNotice('b', isRead: true)]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      await pumpEventQueue();

      await n.refresh();
      var s = c.read(noticesProvider);
      expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);

      readGate.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue();
      s = c.read(noticesProvider);
      expect(s.pendingOps, isEmpty);
    });

    test(
      'overlapping fetches are deduplicated by the in-flight guard',
      () async {
        final repo = FakeNoticeRepository([fakeNotice('a')]);
        final gate = Completer<Result<List<Notice>>>();
        repo.fetchHandler = (_) => gate.future;
        final c = _container(repo);
        addTearDown(c.dispose);
        c.read(noticesProvider); // schedules initial fetch → pending on gate
        await pumpEventQueue();
        expect(repo.fetchCalls, 1);

        // Refresh while initial load is in flight → no second request.
        await c.read(noticesProvider.notifier).refresh();
        expect(repo.fetchCalls, 1);

        gate.complete(Success([fakeNotice('a')]));
        await pumpEventQueue();
        expect(c.read(noticesProvider).status, NoticesStatus.ready);
      },
    );

    test('provider disposal during pending op is safe', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      final gate = Completer<Result<Notice>>();
      repo.readHandler = (id) => gate.future;
      final c = _container(repo);
      await _ready(c);
      c.read(noticesProvider.notifier).toggleExpanded('a');
      await pumpEventQueue();
      c.dispose();
      gate.complete(Success(fakeNotice('a', isRead: true)));
      await pumpEventQueue(); // must not throw
    });
  });

  group('retry context safety', () {
    test('stale individual retry is a no-op after state moved on', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      var fail = true;
      repo.readHandler = (id) async => fail
          ? const FailureResult(ServerFailure())
          : Success(fakeNotice(id, isRead: true));
      repo.bulkHandler = () async => const Success(1);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      final n = c.read(noticesProvider.notifier);
      n.toggleExpanded('a');
      await pumpEventQueue();
      expect(c.read(noticesProvider).saveFailure, isNotNull);

      // Bulk succeeds before user retries the individual failure.
      fail = false;
      n.markAllRead();
      await pumpEventQueue();
      expect(c.read(noticesProvider).notices.every((x) => x.isRead), isTrue);

      n.retrySave(); // targets cleared failure → no-op
      await pumpEventQueue();
      expect(repo.markReadCalls, 1); // no extra individual save
    });
  });

  group('Phase 10 correctness regressions', () {
    test(
      'stale GET cannot clobber a read committed after it started',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b', isRead: true),
        ]);
        final gate = Completer<Result<List<Notice>>>();
        repo.fetchHandler = (_) => gate.future;
        final c = _container(repo);
        addTearDown(c.dispose);
        // Initial fetch also goes through the gate — complete it first.
        c.read(noticesProvider);
        await pumpEventQueue();
        gate.complete(
          Success([fakeNotice('a'), fakeNotice('b', isRead: true)]),
        );
        await pumpEventQueue();

        final n = c.read(noticesProvider.notifier);
        // GET starts BEFORE the save commits...
        final refreshGate = Completer<Result<List<Notice>>>();
        repo.fetchHandler = (_) => refreshGate.future;
        unawaited(n.refresh());
        await pumpEventQueue();
        // ...save commits while GET is in flight (pending op then completes)...
        n.toggleExpanded('a');
        await pumpEventQueue();
        // ...and the stale GET (processed pre-commit) reports 'a' unread.
        refreshGate.complete(
          Success([fakeNotice('a'), fakeNotice('b', isRead: true)]),
        );
        await pumpEventQueue();
        expect(
          c.read(noticesProvider).notices.firstWhere((x) => x.id == 'a').isRead,
          isTrue,
        );
      },
    );

    test('post-commit response loss reconciles via follow-up fetch', () async {
      final repo = FakeNoticeRepository([
        fakeNotice('a'),
        fakeNotice('b', isRead: true),
      ]);
      // Server committed the read but the response was lost → failure.
      // The reconcile GET (2nd fetch) sees the committed flag.
      repo.readHandler = (id) async =>
          const FailureResult(ServerFailure(message: 'lost'));
      repo.fetchHandler = (_) async => Success([
        fakeNotice('a', isRead: repo.fetchCalls > 1),
        fakeNotice('b', isRead: true),
      ]);
      final c = _container(repo);
      addTearDown(c.dispose);
      await _ready(c);
      c.read(noticesProvider.notifier).toggleExpanded('a');
      await pumpEventQueue();

      final s = c.read(noticesProvider);
      // Rollback happened, failure queued, reconcile restored committed read.
      expect(s.saveFailures, hasLength(1));
      expect(s.notices.firstWhere((x) => x.id == 'a').isRead, isTrue);
      expect(repo.fetchCalls, 2); // initial + reconcile
    });

    test(
      'back-to-back failures queue separately; retry targets its own op',
      () async {
        final repo = FakeNoticeRepository([
          fakeNotice('a'),
          fakeNotice('b'),
          fakeNotice('c', isRead: true),
        ]);
        repo.readHandler = (id) async => const FailureResult(ServerFailure());
        final c = _container(repo);
        addTearDown(c.dispose);
        await _ready(c);
        final n = c.read(noticesProvider.notifier);
        n.toggleExpanded('a');
        n.toggleExpanded('b');
        await pumpEventQueue();

        var s = c.read(noticesProvider);
        expect(s.saveFailures, hasLength(2));
        expect(s.saveFailures[0].noticeId, 'a');
        expect(s.saveFailures[1].noticeId, 'b');

        n.consumeSaveFailure(); // presents oldest ('a')
        s = c.read(noticesProvider);
        expect(s.saveFailures, hasLength(1));
        expect(s.saveFailures.single.noticeId, 'b');

        // Retry the 'b' context specifically — 'a' stays queued & unretried.
        final bFailure = s.saveFailures.single;
        n.retrySave(bFailure);
        await pumpEventQueue();
        s = c.read(noticesProvider);
        expect(repo.markReadCalls, 3); // a, b, retried b
        // 'a' was consumed (presented); retried 'b' failed again → re-queued.
        expect(s.saveFailures, hasLength(1));
        expect(s.saveFailures.single.noticeId, 'b');
      },
    );
  });
}
