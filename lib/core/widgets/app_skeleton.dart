import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Static placeholder box for skeleton rows. Stateless per the project's
/// strict stateless-UI rule — the assessment requires skeleton placeholders,
/// not a mandatory shimmer animation, so no AnimationController is owned.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius = 6,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final extension = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: extension.skeletonBase,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
