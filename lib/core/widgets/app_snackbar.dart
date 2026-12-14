import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppSnackbar {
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
