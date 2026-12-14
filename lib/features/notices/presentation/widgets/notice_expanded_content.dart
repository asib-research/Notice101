import 'package:material_ui/material_ui.dart';

/// Expanded in-place notice body. Pure presentation — expansion state and
/// the optimistic read flow are owned by the notifier.
class NoticeExpandedContent extends StatelessWidget {
  const NoticeExpandedContent({super.key, required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(body, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
