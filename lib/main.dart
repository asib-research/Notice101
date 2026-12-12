import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'app/app.dart';
import 'app/bootstrap.dart';

Future<void> main() async {
  await bootstrap();
  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: AppConfig.supportedLocales,
        path: AppConfig.translationsPath,
        fallbackLocale: AppConfig.fallbackLocale,
        child: const Notice101App(),
      ),
    ),
  );
}
