import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Composition-root initialization run before the widget tree exists.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
}
