import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/client_management/presentation/providers/clients_provider.dart';
import '../features/dashboard/presentation/pages/splash_page.dart';
import '../features/location/presentation/providers/countries_provider.dart';
import '../features/settings/presentation/controllers/app_language_controller.dart';
import '../theme/app_theme.dart';

/// Global scroll behavior enabling mouse, touch, trackpad and stylus dragging
/// across desktop web and mobile platforms.
class AlpAppScrollBehavior extends MaterialScrollBehavior {
  const AlpAppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

/// Root application widget for ALP mobile app.
class AlpMobileApp extends ConsumerWidget {
  /// Creates [AlpMobileApp].
  const AlpMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(clientsStartupProvider);
    ref.watch(locationStartupProvider);

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        final isEnglish = languageCode == 'en';

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          scrollBehavior: const AlpAppScrollBehavior(),
          title: 'ALP Astrology',
          theme: AppTheme.light(isEnglish: isEnglish),
          home: const SplashPage(),
        );
      },
    );
  }
}
