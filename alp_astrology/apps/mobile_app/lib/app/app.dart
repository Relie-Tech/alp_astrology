import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/client_management/presentation/providers/clients_provider.dart';
import '../features/dashboard/presentation/pages/splash_page.dart';
import '../features/settings/presentation/controllers/app_language_controller.dart';
import '../theme/app_theme.dart';

/// Root application widget for ALP mobile app.
class AlpMobileApp extends ConsumerWidget {
  /// Creates [AlpMobileApp].
  const AlpMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(clientsStartupProvider);

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        final isEnglish = languageCode == 'en';

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ALP Astrology',
          theme: AppTheme.light(isEnglish: isEnglish),
          home: const SplashPage(),
        );
      },
    );
  }
}
