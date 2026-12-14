import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_card.dart';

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

  final ValueChanged<String> onToggleRead;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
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
