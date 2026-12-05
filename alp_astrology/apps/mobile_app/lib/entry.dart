import 'dart:ui';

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

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('[FlutterError] ${details.exception}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('[PlatformError] $error\n$stack');
    return true;
  };

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('[FirebaseInit] Handled initialization: $e');
  }

  try {
    AppBootstrap.configureDependencies();
  } catch (e) {
    debugPrint('[Bootstrap] configureDependencies warning: $e');
  }

  try {
    await initializeDateFormatting('ta');
  } catch (e) {
    debugPrint('[DateFormatting] Warning: $e');
  }

  List<Override> overrides = const <Override>[];
  try {
    overrides = await createIsarProviderOverrides();
  } catch (e, stack) {
    debugPrint('[IsarInit] Critical DB error: $e\n$stack');
  }

  try {
    await loadAppPreferences();
  } catch (e) {
    debugPrint('[AppPreferences] Warning: $e');
  }

  try {
    await loadAppLicense();
  } catch (e) {
    debugPrint('[AppLicense] Warning: $e');
  }

  try {
    await loadCalculationPreferences();
  } catch (e) {
    debugPrint('[CalculationPreferences] Warning: $e');
  }

  runApp(
    ProviderScope(
      overrides: overrides,
      child: const AlpMobileApp(),
    ),
  );
}
