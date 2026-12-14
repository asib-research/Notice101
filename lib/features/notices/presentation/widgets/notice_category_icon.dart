import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice_category.dart';

/// Pale-teal rounded-square category badge shown on each notice card.
class NoticeCategoryIcon extends StatelessWidget {
  const NoticeCategoryIcon({
    super.key,
    required this.category,
    this.semanticLabel,
  });

  final NoticeCategory category;
  final String? semanticLabel;

  IconData get _icon => switch (category) {
    NoticeCategory.classes => Icons.menu_book_outlined,
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<AppThemeExtension>()!;
    return Container(
      width: AppIconSizes.categoryBadge,
      height: AppIconSizes.categoryBadge,
      decoration: BoxDecoration(
        color: extension.accentSurface,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Icon(
        _icon,
        size: AppIconSizes.md,
        color: theme.colorScheme.primary,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
