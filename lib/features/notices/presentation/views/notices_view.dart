import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/app_error_state.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../states/notice_filter.dart';
import '../states/notices_state.dart';
import '../viewmodels/notices_notifier.dart';
import '../widgets/app_preferences_menu.dart';
import '../widgets/debug_mock_controls.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_list.dart';
import '../widgets/notice_list_skeleton.dart';

class NoticesView extends ConsumerWidget {
  const NoticesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<NoticesUiState>(noticesProvider, (previous, next) {
      _presentSaveFailures(context, ref, previous, next);
      _presentLoadFailure(context, ref, previous, next);
      _presentUndoOffers(context, ref, previous, next);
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
                selectedCategory: state.selectedCategory,
                onCategoryChanged: notifier.setCategory,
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
            : info.targetIsRead
            ? 'notices.saveError.individual'.tr()
            : 'notices.saveError.unread'.tr(),
        onRetry: () => ref.read(noticesProvider.notifier).retrySave(info),
      );
    }
    final notifier = ref.read(noticesProvider.notifier);
    for (var i = 0; i < presented; i++) {
      notifier.consumeSaveFailure();
    }
  }

  void _presentUndoOffers(
    BuildContext context,
    WidgetRef ref,
    NoticesUiState? previous,
    NoticesUiState next,
  ) {
    final queue = next.undoTokens;
    if (queue.isEmpty) return;
    final prev = previous?.undoTokens ?? const <UndoInfo>[];
    var presented = 0;
    for (final token in queue) {
      if (prev.any((p) => identical(p, token))) continue;
      presented++;
      final markedRead = token.expectedCurrent;
      AppSnackbar.show(
        context,
        message: markedRead
            ? 'notices.undo.markedRead'.tr()
            : 'notices.undo.markedUnread'.tr(),
        actionLabel: 'common.undo'.tr(),
        onAction: () =>
            ref.read(noticesProvider.notifier).undoReadToggle(token),
      );
    }
    final notifier = ref.read(noticesProvider.notifier);
    for (var i = 0; i < presented; i++) {
      notifier.consumeUndoToken();
    }
  }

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
      if (!state.hasCategoryNotices) {
        return _refreshable(
          AppEmptyState(
            icon: Icons.filter_list_off_outlined,
            title: 'notices.categoryEmpty.title'.tr(),
            message: 'notices.categoryEmpty.message'.tr(),
            action: TextButton(
              onPressed: () => notifier.setCategory(null),
              child: Text('notices.resetCategory'.tr()),
            ),
          ),
        );
      }
      if (state.filter is FilterUnread && state.selectedCategory != null) {
        return _refreshable(
          AppEmptyState(
            icon: Icons.done_all,
            title: 'notices.categoryUnreadEmpty.title'.tr(),
            message: 'notices.categoryUnreadEmpty.message'.tr(),
            action: TextButton(
              onPressed: () => notifier.setCategory(null),
              child: Text('notices.resetCategory'.tr()),
            ),
          ),
        );
      }

      return _refreshable(
        AppEmptyState(
          icon: Icons.done_all,
          title: 'notices.caughtUp.title'.tr(),
          message: 'notices.caughtUp.message'.tr(),
        ),
      );
    }

    return NoticeList(
      notices: state.visibleNotices,
      expandedIds: state.expandedIds,
      onToggle: notifier.toggleExpanded,
      onToggleRead: notifier.toggleReadStatus,
    );
  }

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
