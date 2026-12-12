import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Dark floating snackbar with an optional contrasting Retry action.
/// Single canonical helper — never call ScaffoldMessenger ad hoc.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    String? retryLabel,
    VoidCallback? onRetry,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: (onRetry == null)
              ? null
              : SnackBarAction(
                  label: retryLabel ?? 'common.retry'.tr(),
                  onPressed: onRetry,
                ),
        ),
      );
  }
}
