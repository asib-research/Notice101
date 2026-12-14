import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Dark floating snackbar with an optional contrasting action.
/// Single canonical helper — never call ScaffoldMessenger ad hoc.
/// [onRetry]/[retryLabel] and [onAction]/[actionLabel] are alternative action
/// slots; pass at most one pair (BF02 Undo uses the generic action slot).
abstract final class AppSnackbar {
  /// Shows the snackbar and returns its controller so callers can chain
  /// follow-up effects (e.g. draining a queue of one-time messages).
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context, {
    required String message,
    String? retryLabel,
    VoidCallback? onRetry,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final label = onRetry != null
        ? (retryLabel ?? 'common.retry'.tr())
        : actionLabel;
    final callback = onRetry ?? onAction;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: (callback == null || label == null)
            ? null
            : SnackBarAction(label: label, onPressed: callback),
      ),
    );
  }
}
