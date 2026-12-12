import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/widgets/app_badge.dart';
import 'package:notice_101/core/widgets/app_button.dart';
import 'package:notice_101/core/widgets/app_empty_state.dart';
import 'package:notice_101/core/widgets/app_error_state.dart';
import 'package:notice_101/core/widgets/app_filter_chip.dart';
import 'package:notice_101/core/widgets/app_skeleton.dart';
import 'package:notice_101/core/widgets/responsive_container.dart';

Widget wrap(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppBadge', () {
    testWidgets('hidden at zero, shows count when positive', (tester) async {
      await tester.pumpWidget(wrap(const AppBadge(count: 0)));
      expect(find.byType(Container), findsNothing);

      await tester.pumpWidget(wrap(const AppBadge(count: 3)));
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('AppFilterChip', () {
    testWidgets('reports selection changes', (tester) async {
      var selected = false;
      await tester.pumpWidget(
        wrap(
          AppFilterChip(
            label: 'Unread',
            selected: selected,
            onSelected: (v) => selected = v,
          ),
        ),
      );

      await tester.tap(find.text('Unread'));
      expect(selected, isTrue);
    });
  });

  group('AppButton', () {
    testWidgets('fires onPressed and disables while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(AppButton(label: 'Retry', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Retry'));
      expect(taps, 1);

      await tester.pumpWidget(
        wrap(
          AppButton(label: 'Retry', onPressed: () => taps++, isLoading: true),
        ),
      );
      await tester.tap(find.text('Retry'), warnIfMissed: false);
      expect(taps, 1);
    });
  });

  group('AppEmptyState', () {
    testWidgets('renders icon, title and message', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AppEmptyState(
            icon: Icons.inbox_outlined,
            title: 'No notices yet',
            message: 'New notices will appear here',
          ),
        ),
      );

      expect(find.text('No notices yet'), findsOneWidget);
      expect(find.text('New notices will appear here'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });
  });

  group('AppErrorState', () {
    testWidgets('retry button invokes callback', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        wrap(
          AppErrorState(
            title: "Couldn't load notices",
            message: 'Check your connection and try again.',
            onRetry: () => retries++,
            retryLabel: 'Retry',
          ),
        ),
      );

      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });
  });

  group('AppSkeleton', () {
    testWidgets('renders a sized placeholder', (tester) async {
      await tester.pumpWidget(wrap(const AppSkeleton(width: 100, height: 14)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('ResponsiveContainer', () {
    testWidgets('caps content width on wide screens', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrap(
          const ResponsiveContainer(
            child: SizedBox.expand(child: Placeholder()),
          ),
        ),
      );

      final box = tester.getSize(
        find.descendant(
          of: find.byType(ResponsiveContainer),
          matching: find.byType(ConstrainedBox),
        ),
      );
      expect(box.width, lessThanOrEqualTo(680));
    });
  });
}
