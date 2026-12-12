import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/responsive_container.dart';

/// Temporary bootstrap surface shown at `/` until the Notices screen lands
/// in Phase 10. Intentionally minimal — not a feature implementation.
class BootstrapView extends StatelessWidget {
  const BootstrapView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'app.bootstrap.title'.tr(),
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'app.bootstrap.subtitle'.tr(),
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
