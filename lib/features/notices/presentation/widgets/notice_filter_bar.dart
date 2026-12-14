import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../states/notice_filter.dart';

/// All / Unread filter chips plus optional trailing controls (header actions
/// and the preferences menu). Everything lives in one `Wrap` so narrow
/// screens and large text reflow instead of overflowing (Phase 11).
/// The Unread chip announces its count through a composed semantic label.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    super.key,
    required this.filter,
    required this.unreadCount,
    required this.onChanged,
    this.trailing = const <Widget>[],
  });

  final NoticeFilter filter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onChanged;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final unreadLabel = 'notices.filter.unread'.tr();
    return Wrap(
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
    );
  }
}
