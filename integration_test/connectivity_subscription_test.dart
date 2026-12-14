import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

/// Regression test for the Phase 13 device defect: the mock adapter's
/// `isOnline` probe read `connectivityProvider.future`, which never
/// completed because nothing kept the StreamProvider subscribed — the
/// real app showed an infinite skeleton on device. The probe now calls
/// `Connectivity().checkConnectivity()` directly; this test proves the
/// full provider chain + real GET completes on a device.
///
///   fvm flutter test integration_test/connectivity_subscription_test.dart -d `<device>`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('real GET through the provider chain completes on device', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final repo = await container
        .read(noticeRepositoryProvider.future)
        .timeout(const Duration(seconds: 30));
    final result = await repo.fetchNotices().timeout(
      const Duration(seconds: 30),
    );
    final count = result.fold<List<Notice>?>(
      onSuccess: (notices) => notices,
      onFailure: (_) => null,
    );
    expect(count, hasLength(12));
  }, timeout: const Timeout(Duration(seconds: 90)));
}
