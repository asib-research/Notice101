import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart' show Locale;

/// Deterministic widget-test loader: reads the real translation JSON files
/// synchronously via dart:io. Inside testWidgets' FakeAsync zone the default
/// RootBundleAssetLoader's platform-channel asset IO does not reliably
/// complete for widgets mounted after the first test in a file, which left
/// MaterialApp's Localizations stuck on SizedBox.shrink. File reads keep the
/// exact same translation content without real async.
class FileSyncAssetLoader extends AssetLoader {
  const FileSyncAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.toString().replaceAll('_', '-')}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}
