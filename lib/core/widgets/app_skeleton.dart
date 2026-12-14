import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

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
