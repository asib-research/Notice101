import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../../domain/entities/notice_category.dart';
import '../states/notice_filter.dart';

/// All / Unread filter chips, the BF01 category chips, and optional trailing
/// controls (header actions and the preferences menu). Everything lives in
/// reflow-safe `Wrap`s so narrow screens and large text never overflow
/// (Phase 11). The Unread chip announces its count through a composed
/// semantic label; category chips are single-select with `null` = all.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.filter,
    required this.unreadCount,
    required this.onChanged,
    required this.selectedCategory,
    required this.onCategoryChanged,
    this.trailing = const <Widget>[],
  });

  final NoticeFilter filter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onChanged;
  final NoticeCategory? selectedCategory;
  final ValueChanged<NoticeCategory?> onCategoryChanged;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final unreadLabel = 'notices.filter.unread'.tr();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppFilterChip(
              label: 'notices.filter.all'.tr(),
              selected: filter is FilterAll,
              onSelected: (_) => onChanged(const FilterAll()),
            ),
            AppFilterChip(
              label: unreadLabel,
              selected: filter is FilterUnread,
              avatar: unreadCount > 0 ? AppBadge(count: unreadCount) : null,
              semanticLabel: unreadCount > 0
                  ? '$unreadLabel, ${'notices.semantics.unreadCount'.tr(namedArgs: {'count': '$unreadCount'})}'
                  : unreadLabel,
              onSelected: (_) => onChanged(const FilterUnread()),
            ),
            ...trailing,
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppFilterChip(
              label: 'notices.filter.categoryAll'.tr(),
              selected: selectedCategory == null,
              onSelected: (_) => onCategoryChanged(null),
            ),
            for (final category in NoticeCategory.values)
              AppFilterChip(
                label: 'notices.category.${category.id}'.tr(),
                selected: selectedCategory == category,
                onSelected: (_) => onCategoryChanged(category),
              ),
          ],
        ),
      ],
    );
  }
}
