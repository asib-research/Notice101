import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/notice.dart';
import 'notice_attachment_chip.dart';

/// Expanded in-place notice body plus BF02/BF03 affordances: the optional
/// attachment chip and an accessible mark-read/unread button (the
/// non-gesture alternative to swiping). Pure presentation — all state and
/// mutations are owned by the notifier via [onToggleRead].
class NoticeExpandedContent extends StatelessWidget {
  const NoticeExpandedContent({
    super.key,
    required this.body,
    required this.notice,
    required this.onToggleRead,
  });

  final String body;
  final Notice notice;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionLabel = notice.isRead
        ? 'notices.action.markUnread'.tr()
        : 'notices.action.markRead'.tr();
    final attachment = notice.attachment;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              if (attachment != null)
                NoticeAttachmentChip(attachment: attachment),
              const Spacer(),
              IconButton(
                onPressed: onToggleRead,
                tooltip: actionLabel,
                icon: Icon(
                  notice.isRead
                      ? Icons.mark_email_unread_outlined
                      : Icons.mark_email_read_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
