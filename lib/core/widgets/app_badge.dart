import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../theme/app_theme.dart';

/// Small count pill (unread badge). Text, not color-only, so it stays
/// accessible; hidden when [count] is zero or less.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.count,
    this.label,
    this.semanticLabel,
  });

  final int count;
  final String? label;

  /// Optional screen-reader label replacing the bare count (e.g. "5 unread").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final extension = theme.extension<AppThemeExtension>()!;
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: 2),
      decoration: BoxDecoration(
        color: extension.accentSurface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: theme.colorScheme.primary),
      ),
      child: Text(
        label ?? '$count',
        style: theme.textTheme.labelLarge?.copyWith(
          color: extension.accentText,
        ),
      ),
    );
    if (semanticLabel == null) return badge;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: badge,
    );
  }
}
