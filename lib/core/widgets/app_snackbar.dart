import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Dark floating snackbar with an optional contrasting Retry action.
/// Single canonical helper — never call ScaffoldMessenger ad hoc.
abstract final class AppSnackbar {
  /// Shows the snackbar and returns its controller so callers can chain
  /// follow-up effects (e.g. draining a queue of one-time messages).
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required String message,
    String? retryLabel,
    VoidCallback? onRetry,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return ScaffoldMessenger.of(context).showSnackBar(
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
