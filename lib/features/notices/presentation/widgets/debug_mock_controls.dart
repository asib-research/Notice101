import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers/debug_flags_provider.dart';
import '../../../../core/debug/mock_debug_controls.dart';

/// Debug-build-only entry point for the deterministic mock controls. Hidden
/// entirely in release builds; opens a small bottom sheet bound to the same
/// [MockDebugControls] instance the repository's mock adapter uses.
class DebugMockControlsButton extends ConsumerWidget {
  const DebugMockControlsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.science_outlined),
      tooltip: 'debug.mockControls'.tr(),
      visualDensity: VisualDensity.compact,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const _DebugControlsSheet(),
      ),
    );
  }
}

class _DebugControlsSheet extends ConsumerWidget {
  const _DebugControlsSheet();

  /// Mutates the shared controls object, then bumps the revision provider so
  /// this stateless sheet rebuilds its indicators — no widget-local state.
  void _mutate(WidgetRef ref, void Function(MockDebugControls) change) {
    change(ref.read(mockDebugControlsProvider));
    ref.read(debugControlsRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Subscribe to flag mutations; controls themselves are plain mutable
    // flags owned by the provider, not reactive state.
    ref.watch(debugControlsRevisionProvider);
    final controls = ref.read(mockDebugControlsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'debug.mockControls'.tr(),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'debug.controlsHint'.tr(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              _OneShotTile(
                label: 'debug.failNextLoad'.tr(),
                armed: controls.failNextLoad,
                onTap: () => _mutate(ref, (c) => c.failNextLoad = true),
              ),
              _OneShotTile(
                label: 'debug.failNextSave'.tr(),
                armed: controls.failNextSave,
                onTap: () => _mutate(ref, (c) => c.failNextSave = true),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('debug.emptyResponse'.tr()),
                value: controls.emptyResponse,
                onChanged: (v) => _mutate(ref, (c) => c.emptyResponse = v),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _mutate(ref, (c) {
                    c.failNextLoad = false;
                    c.failNextSave = false;
                    c.emptyResponse = false;
                  }),
                  child: Text('debug.restoreNormal'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OneShotTile extends StatelessWidget {
  const _OneShotTile({
    required this.label,
    required this.armed,
    required this.onTap,
  });

  final String label;
  final bool armed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: armed
          ? Text(
              '•',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 20,
              ),
            )
          : const Icon(Icons.chevron_right),
      onTap: armed ? null : onTap,
    );
  }
}
