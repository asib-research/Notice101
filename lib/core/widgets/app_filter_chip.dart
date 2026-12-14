import 'package:material_ui/material_ui.dart';

/// Canonical filter chip — selected = accent-surface fill + primary border +
/// accent text (accessible teal styling); unselected = neutral outlined.
/// Styling lives in `ChipTheme`; this widget only expresses intent.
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

  /// Optional composed screen-reader label. When provided it replaces the
  /// chip's default semantics node (button + selected + label) so callers
  /// can announce extra state such as an unread count.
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
