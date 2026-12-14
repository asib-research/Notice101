import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import '../theme/app_colors.dart';

/// Canonical teal action button (Retry, Mark all read, primary CTAs).
/// One implementation — feature code must not restyle buttons ad hoc.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? const SizedBox(
              width: AppIconSizes.sm,
              height: AppIconSizes.sm,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : (icon == null ? const SizedBox.shrink() : Icon(icon)),
      label: Text(label),
      style: FilledButton.styleFrom(
        // primaryStrong keeps white label text ≥4.5:1 (brand primary only
        // reaches ≈3.7:1) — Phase 11 a11y decision.
        backgroundColor: AppColors.primaryStrong,
        minimumSize: const Size(0, 44), // accessible touch target
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        textStyle: theme.textTheme.labelLarge,
      ),
    );
  }
}
