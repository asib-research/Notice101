import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/theme_mode_provider.dart';

/// Compact preferences menu: language (EN/BN via EasyLocalization) and
/// theme mode (system/light/dark via [appThemeModeProvider]).
///
/// Lives inside the filter bar's `Wrap`, so narrow screens reflow instead
/// of overflowing (Phase 11 responsive refinement).
class AppPreferencesMenu extends ConsumerWidget {
  const AppPreferencesMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appThemeModeProvider);
    final languageCode = context.locale.languageCode;

    return PopupMenuButton<String>(
      tooltip: 'prefs.title'.tr(),
      icon: const Icon(Icons.tune),
      onSelected: (value) {
        if (value.startsWith('lang:')) {
          context.setLocale(Locale(value.substring('lang:'.length)));
        } else {
          ref.read(appThemeModeProvider.notifier).set(switch (value) {
            'theme:light' => ThemeMode.light,
            'theme:dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          });
        }
      },
      itemBuilder: (context) => [
        _sectionLabel(context, 'prefs.language'.tr()),
        _item(
          context,
          value: 'lang:en',
          label: 'prefs.language.en'.tr(),
          selected: languageCode == 'en',
        ),
        _item(
          context,
          value: 'lang:bn',
          label: 'prefs.language.bn'.tr(),
          selected: languageCode == 'bn',
        ),
        const PopupMenuDivider(),
        _sectionLabel(context, 'prefs.theme'.tr()),
        _item(
          context,
          value: 'theme:system',
          label: 'prefs.theme.system'.tr(),
          icon: Icons.brightness_auto_outlined,
          selected: themeMode == ThemeMode.system,
        ),
        _item(
          context,
          value: 'theme:light',
          label: 'prefs.theme.light'.tr(),
          icon: Icons.light_mode_outlined,
          selected: themeMode == ThemeMode.light,
        ),
        _item(
          context,
          value: 'theme:dark',
          label: 'prefs.theme.dark'.tr(),
          icon: Icons.dark_mode_outlined,
          selected: themeMode == ThemeMode.dark,
        ),
      ],
    );
  }

  PopupMenuItem<String> _sectionLabel(BuildContext context, String label) {
    return PopupMenuItem<String>(
      enabled: false,
      height: 32,
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  PopupMenuItem<String> _item(
    BuildContext context, {
    required String value,
    required String label,
    IconData? icon,
    required bool selected,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: icon == null ? null : Icon(icon, size: 18),
          ),
          Expanded(child: Text(label)),
          if (selected) const Icon(Icons.check, size: 18),
        ],
      ),
    );
  }
}
