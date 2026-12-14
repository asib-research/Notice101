import 'package:material_ui/material_ui.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.avatar,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Widget? avatar;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final chip = FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      avatar: avatar,
      showCheckmark: false,
      side: selected
          ? BorderSide(color: Theme.of(context).colorScheme.primary)
          : null,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    final spoken = semanticLabel;
    if (spoken == null) return chip;
    return Semantics(
      button: true,
      selected: selected,
      label: spoken,
      excludeSemantics: true,
      child: chip,
    );
  }
}
