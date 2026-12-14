import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/notice.dart';

/// BF03 display-only attachment chip. Rendered only when the notice carries
/// valid attachment metadata; never tappable — no download, viewer, or
/// navigation exists for it. Theme-driven colors, accessible semantic label.
class NoticeAttachmentChip extends StatelessWidget {
  const NoticeAttachmentChip({super.key, required this.attachment});

  final NoticeAttachment attachment;

  IconData get _icon => switch (attachment.type) {
    'image' => Icons.image_outlined,
    'doc' => Icons.description_outlined,
    _ => Icons.picture_as_pdf_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<AppThemeExtension>()!;
    final label = 'notices.attachment.label'.tr();
    return Semantics(
      label: '$label: ${attachment.name}',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xxs,
        ),
        decoration: BoxDecoration(
          color: extension.accentSurface,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(color: extension.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 16, color: extension.accentText),
            const SizedBox(width: AppSpace.xxs),
            Flexible(
              child: Text(
                attachment.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: extension.accentText,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
