import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

/// Lazy vertical list of notice cards keyed by stable notice id.
class NoticeList extends StatelessWidget {
  const NoticeList({
    super.key,
    required this.notices,
    required this.expandedIds,
    required this.onToggle,
  });

  final List<Notice> notices;
  final Set<String> expandedIds;
  final ValueChanged<String> onToggle;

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
        return NoticeCard(
          key: ValueKey(notice.id),
          notice: notice,
          expanded: expandedIds.contains(notice.id),
          onTap: () => onToggle(notice.id),
        );
      },
    );
  }
}
