import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_skeleton.dart';

/// Five skeleton rows matching the notice-card layout (rounded square icon
/// placeholder + two text lines). Honors reduced-motion preferences by
/// rendering static placeholders instead of the pulse animation.
class NoticeListSkeleton extends StatelessWidget {
  const NoticeListSkeleton({super.key, this.rowCount = 5});

  final int rowCount;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      label: 'notices.semantics.loading'.tr(),
      child: Column(
        children: [
          for (var i = 0; i < rowCount; i++) ...[
            if (i > 0) const SizedBox(height: AppLayout.cardGap),
            _SkeletonRow(reduceMotion: reduceMotion),
          ],
        ],
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    Widget bar({double? width, required double height, double radius = 6}) {
      if (reduceMotion) {
        final extension = Theme.of(context).extension<AppThemeExtension>()!;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: extension.skeletonBase,
            borderRadius: BorderRadius.circular(radius),
          ),
        );
      }
      return AppSkeleton(width: width, height: height, borderRadius: radius);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        bar(width: 44, height: 44, radius: AppRadii.sm),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(width: 160, height: 16),
              const SizedBox(height: AppSpace.xs),
              bar(width: 110, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
