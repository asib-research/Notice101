import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Strict stateless-UI architecture enforcement (Phase 10.1).
///
/// Scans every project-owned Dart file under lib/ for prohibited
/// stateful-widget patterns. Comments and string literals are stripped
/// before matching to avoid false positives; generated files (*.g.dart,
/// *.freezed.dart) are excluded because they are tool output, not
/// project-owned source.
///
/// NOTE: this is regex-based enforcement, not a proof of complete
/// compliance — it is combined with manual source review per phase.
void main() {
  final dartFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            !f.path.endsWith('.freezed.dart'),
      )
      .toList();

  test('lib/ scan found project-owned Dart files', () {
    expect(dartFiles, isNotEmpty, reason: 'lib/ scan found no Dart files');
  });

  /// Removes line/block comments and string literals so patterns inside
  /// them can't trigger false positives.
  String sanitize(String src) {
    final buf = StringBuffer();
    var i = 0;
    while (i < src.length) {
      final c = src[i];
      final two = i + 1 < src.length ? src.substring(i, i + 2) : '';
      if (two == '//') {
        final end = src.indexOf('\n', i);
        i = end == -1 ? src.length : end;
      } else if (two == '/*') {
        final end = src.indexOf('*/', i + 2);
        i = end == -1 ? src.length : end + 2;
      } else if (c == "'" || c == '"') {
        // Skip string literal (handles triple-quoted and raw prefixes
        // conservatively — interpolation edge cases are acceptable here).
        final quote = c;
        var j = i + 1;
        while (j < src.length) {
          if (src[j] == '\\') {
            j += 2;
            continue;
          }
          if (src[j] == quote) break;
          j++;
        }
        i = j + 1;
      } else {
        buf.write(c);
        i++;
      }
    }
    return buf.toString();
  }

  final prohibited = <String, RegExp>{
    'StatefulWidget/ConsumerStatefulWidget subclass': RegExp(
      r'extends\s+(?:ConsumerStatefulWidget|StatefulWidget)\b',
    ),
    'State/ConsumerState subclass': RegExp(
      r'extends\s+(?:ConsumerState|State)\s*<',
    ),
    'createState()': RegExp(r'\bcreateState\s*\('),
    'StatefulBuilder': RegExp(r'\bStatefulBuilder\s*\('),
    'Hook widgets': RegExp(r'\bHook(?:Consumer)?Widget\b'),
    'flutter_hooks import': RegExp(r"package:flutter_hooks"),
    'setState()': RegExp(r'\bsetState\s*\('),
    'widget lifecycle state hooks': RegExp(
      r'\b(?:initState|didChangeDependencies|didUpdateWidget|reassemble)\s*\(',
    ),
    'ticker provider mixins': RegExp(
      r'\b(?:SingleTickerProviderStateMixin|TickerProviderStateMixin)\b',
    ),
    'widget-owned controllers/subscriptions': RegExp(
      r'\b(?:AnimationController|ScrollController|TextEditingController|'
      r'PageController|TabController|StreamSubscription|FocusNode)\s*[(<]',
    ),
    'manual provider listener': RegExp(r'\blistenManual\s*\('),
  };

  for (final entry in prohibited.entries) {
    test('${entry.key} absent from lib/', () {
      final violations = <String>[];
      for (final file in dartFiles) {
        final src = sanitize(file.readAsStringSync());
        final lines = src.split('\n');
        for (var i = 0; i < lines.length; i++) {
          if (entry.value.hasMatch(lines[i])) {
            violations.add('${file.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
      expect(
        violations,
        isEmpty,
        reason:
            'Strict stateless architecture violated — project-owned UI must '
            'use StatelessWidget/ConsumerWidget with Riverpod for state.\n'
            '${violations.join('\n')}',
      );
    });
  }

  test('sanity: sanitizer strips comments but keeps code', () {
    final sample = sanitize('''
      // setState(() => x = 1);
      /* StatefulWidget */
      final s = 'setState('; // setState(
      class A extends StatefulWidget {}
    ''');
    expect(sample.contains('StatefulWidget'), isTrue);
    expect(RegExp(r'\bsetState\s*\(').hasMatch(sample), isFalse);
    expect(RegExp(r'StatefulBuilder').hasMatch(sample), isFalse);
  });
}
