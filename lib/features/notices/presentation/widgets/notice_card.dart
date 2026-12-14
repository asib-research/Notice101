import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';
import 'notice_category_icon.dart';
import 'notice_expanded_content.dart';

/// Single notice row: category badge, localized title, time • category
/// metadata, teal "New" marker for unread, subdued treatment for read, and
/// in-place expansion. Tapping is delegated — all state lives in the notifier.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  /// BF02 accessible alternative to the swipe gesture — toggles read status
  /// through the same notifier path.
  final VoidCallback onToggleRead;

  String _title(BuildContext context) =>
      context.locale.languageCode == 'bn' ? notice.titleBn : notice.titleEn;

  String _body(BuildContext context) =>
      context.locale.languageCode == 'bn' ? notice.bodyBn : notice.bodyEn;

  String _categoryLabel(BuildContext context) =>
      'notices.category.${notice.category.id}'.tr();

  /// HH:mm:ss → locale-aware time via MaterialLocalizations (no intl needed).
  /// Invalid input hides the time rather than crashing (approved strategy).
  String _time(BuildContext context) {
    try {
      final parts = notice.publishedAt.split(':');
      if (parts.length != 3) return '';
      final time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
      return MaterialLocalizations.of(context).formatTimeOfDay(time);
    } on FormatException {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<AppThemeExtension>()!;
    final isUnread = !notice.isRead;
    final title = _title(context);
    final time = _time(context);
    final meta = [
      if (time.isNotEmpty) time,
      _categoryLabel(context),
    ].join(' • ');
    final spokenMeta = [
      if (time.isNotEmpty) time,
      _categoryLabel(context),
    ].join(', ');

    return Semantics(
      button: true,
      expanded: expanded,
      label:
          '$title. $spokenMeta. ${isUnread ? 'notices.semantics.unread'.tr() : 'notices.semantics.read'.tr()}',
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Container(
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: extension.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      NoticeCategoryIcon(
                        category: notice.category,
                        semanticLabel: _categoryLabel(context),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: isUnread
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: isUnread
                                              ? theme.colorScheme.onSurface
                                              : extension.mutedText,
                                        ),
                                  ),
                                ),
                                if (isUnread) ...[
                                  const SizedBox(width: AppSpace.xs),
                                  Text(
                                    'notices.new'.tr(),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: extension.accentText,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpace.xxs),
                            Text(meta, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (expanded)
                  NoticeExpandedContent(
                    body: _body(context),
                    notice: notice,
                    onToggleRead: onToggleRead,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
