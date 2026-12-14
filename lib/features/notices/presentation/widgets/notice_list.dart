import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

/// Lazy vertical list of notice cards keyed by stable notice id.
///
/// BF02: each card is wrapped in a horizontal [Dismissible] that toggles
/// read status. `confirmDismiss` always returns false — the notice is never
/// removed or permanently dismissed; the card snaps back while the notifier
/// applies the optimistic update and Undo offer.
class NoticeList extends StatelessWidget {
  const NoticeList({
    super.key,
    required this.notices,
    required this.expandedIds,
    required this.onToggle,
    required this.onToggleRead,
  });

  final List<Notice> notices;
  final Set<String> expandedIds;
  final ValueChanged<String> onToggle;

  /// Swipe/button read-toggle entry point (notifier.toggleReadStatus).
  final ValueChanged<String> onToggleRead;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // Always scrollable so pull-to-refresh works even for short lists.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      itemCount: notices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppLayout.cardGap),
      itemBuilder: (context, index) {
        final notice = notices[index];
        return Dismissible(
          key: ValueKey('swipe_${notice.id}'),
          direction: DismissDirection.horizontal,
          confirmDismiss: (_) async {
            onToggleRead(notice.id);
            return false;
          },
          onDismissed: (_) {},
          child: NoticeCard(
            key: ValueKey(notice.id),
            notice: notice,
            expanded: expandedIds.contains(notice.id),
            onTap: () => onToggle(notice.id),
            onToggleRead: () => onToggleRead(notice.id),
          ),
        );
      },
    );
  }
}
