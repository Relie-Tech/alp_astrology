import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'app/bootstrap/app_bootstrap.dart';
import 'app/app.dart';
import 'app/providers/isar_providers.dart';
import 'features/licensing/presentation/controllers/app_license_controller.dart';
import 'features/settings/presentation/controllers/app_calculation_preferences_controller.dart';
import 'features/settings/presentation/controllers/app_language_controller.dart';

/// Shared app entrypoint for monorepo and IDE run configurations.
Future<void> runAlpMobileApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  AppBootstrap.configureDependencies();

  await initializeDateFormatting('ta');

  final overrides = await createIsarProviderOverrides();
  await loadAppPreferences();
  await loadAppLicense();
  await loadCalculationPreferences();

  runApp(
    ProviderScope(
      overrides: overrides,
      child: const AlpMobileApp(),
    ),
  );
}
