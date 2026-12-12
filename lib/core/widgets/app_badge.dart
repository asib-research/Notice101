import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../theme/app_theme.dart';

/// Small count pill (unread badge). Text, not color-only, so it stays
/// accessible; hidden when [count] is zero or less.
class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.count, this.label});

  final int count;
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final extension = Theme.of(context).extension<AppThemeExtension>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: 2),
      decoration: BoxDecoration(
        color: extension.accentSurface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: Theme.of(context).colorScheme.primary),
      ),
      child: Text(
        label ?? '$count',
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
