import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../theme/app_theme.dart';

/// Centered icon-circle + heading + supporting text (Empty & Caught-up states).
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? iconColor;

  /// Optional call-to-action (e.g. filter-reset button) rendered under the
  /// message. Localized label is the caller's responsibility.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<AppThemeExtension>()!;
    final iconBg = iconColor ?? extension.accentSurface;
    final iconFg = iconColor != null ? Colors.white : theme.colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 44, color: iconFg),
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: extension.mutedText,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpace.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
