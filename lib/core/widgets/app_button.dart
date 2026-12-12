import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';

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
