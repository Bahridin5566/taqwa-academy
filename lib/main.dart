import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import 'app/app.dart';
import 'core/l10n/intl_locale_resolver.dart';
import 'core/platform/android_edge_to_edge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureAndroidEdgeToEdge();
  tz.initializeTimeZones();
  await IntlLocaleResolver.initializeDateFormatting();
  runApp(const TaqwaAcademyApp());
}
