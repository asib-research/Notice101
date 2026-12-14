import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../states/notices_state.dart';
import '../viewmodels/notices_notifier.dart';
import '../widgets/app_preferences_menu.dart';
import '../widgets/debug_mock_controls.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_list.dart';
import '../widgets/notice_list_skeleton.dart';

/// The single Notices screen — all six wireframe states plus caught-up are
/// rendered here from [noticesProvider]; no business logic lives in widgets.
///
/// Strict stateless architecture: one-time UI effects (save-failure and
/// refresh-error snackbars) are handled declaratively via [WidgetRef.listen]
/// inside [build] — no widget-owned lifecycle or mutable state.
class NoticesView extends ConsumerWidget {
  const NoticesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fires only when noticesProvider emits a NEW state — never during
    // build, never on unrelated rebuilds, auto-disposed with the widget.
    ref.listen<NoticesUiState>(noticesProvider, (previous, next) {
      _presentSaveFailures(context, ref, previous, next);
      _presentLoadFailure(context, ref, previous, next);
    });

    final state = ref.watch(noticesProvider);
    final notifier = ref.read(noticesProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'notices.title'.tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              NoticeFilterBar(
                filter: state.filter,
                unreadCount: state.unreadCount,
                onChanged: notifier.setFilter,
                trailing: [
                  const DebugMockControlsButton(),
                  TextButton(
                    onPressed: state.canMarkAllRead
                        ? notifier.markAllRead
                        : null,
                    child: Text('notices.markAllRead'.tr()),
                  ),
                  const AppPreferencesMenu(),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildBody(state, notifier)),
            ],
          ),
        ),
      ),
    );
  }

  /// Presents each newly queued save failure exactly once. Entries already
  /// present in [previous] are skipped, so unrelated rebuilds can't repeat
  /// effects; each snackbar captures its own [SaveFailureInfo] for Retry.
  /// Presented entries are consumed immediately — ScaffoldMessenger
  /// serializes the snackbars itself, preserving FIFO order.
  void _presentSaveFailures(
    BuildContext context,
    WidgetRef ref,
    NoticesUiState? previous,
    NoticesUiState next,
  ) {
    final queue = next.saveFailures;
    if (queue.isEmpty) return;
    final prev = previous?.saveFailures ?? const <SaveFailureInfo>[];
    var presented = 0;
    for (final info in queue) {
      if (prev.any((p) => identical(p, info))) continue;
      presented++;
      AppSnackbar.show(
        context,
        message: info.isBulk
            ? 'notices.saveError.bulk'.tr()
            : 'notices.saveError.individual'.tr(),
        onRetry: () => ref.read(noticesProvider.notifier).retrySave(info),
      );
    }
    final notifier = ref.read(noticesProvider.notifier);
    for (var i = 0; i < presented; i++) {
      notifier.consumeSaveFailure();
    }
  }

  /// Surfaces a refresh/load failure on ready state exactly once per failure
  /// instance — identical re-emissions from unrelated state changes are
  /// skipped; a new failure instance (e.g. after Retry) presents again.
  void _presentLoadFailure(
    BuildContext context,
    WidgetRef ref,
    NoticesUiState? previous,
    NoticesUiState next,
  ) {
    final failure = next.loadFailure;
    if (failure == null || !next.hasLoaded) return;
    if (previous != null && identical(previous.loadFailure, failure)) {
      return;
    }
    AppSnackbar.show(
      context,
      message: 'notices.refreshError'.tr(),
      onRetry: () => ref.read(noticesProvider.notifier).refresh(),
    );
  }

  Widget _buildBody(NoticesUiState state, NoticesNotifier notifier) {
    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: switch (state.status) {
        NoticesStatus.loading when !state.hasLoaded => _refreshable(
          const NoticeListSkeleton(),
        ),
        NoticesStatus.error => _refreshable(
          AppErrorState(
            title: 'notices.error.title'.tr(),
            message: 'notices.error.message'.tr(),
            onRetry: notifier.retryLoad,
          ),
        ),
        _ => _content(state, notifier),
      },
    );
  }

  Widget _content(NoticesUiState state, NoticesNotifier notifier) {
    if (state.isDatasetEmpty) {
      return _refreshable(
        AppEmptyState(
          icon: Icons.campaign_outlined,
          title: 'notices.empty.title'.tr(),
          message: 'notices.empty.message'.tr(),
        ),
      );
    }
    if (state.visibleNotices.isEmpty) {
      // Only reachable under the Unread filter with zero unread and no
      // temporarily retained expanded card — i.e. caught up.
      return _refreshable(
        AppEmptyState(
          icon: Icons.done_all,
          title: 'notices.caughtUp.title'.tr(),
          message: 'notices.caughtUp.message'.tr(),
        ),
      );
    }
    // NoticeList is itself the scrollable — no wrapper needed.
    return NoticeList(
      notices: state.visibleNotices,
      expandedIds: state.expandedIds,
      onToggle: notifier.toggleExpanded,
    );
  }

  /// Keeps pull-to-refresh working for empty/caught-up/error surfaces and
  /// for lists too short to overflow the viewport.
  Widget _refreshable(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: child,
        ),
      ),
    );
  }
}
