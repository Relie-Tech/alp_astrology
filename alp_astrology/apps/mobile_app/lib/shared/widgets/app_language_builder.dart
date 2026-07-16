import 'package:flutter/material.dart';

import '../../features/settings/presentation/controllers/app_language_controller.dart';

/// Rebuilds when [appLanguageNotifier] changes (Preferences → Save).
class AppLanguageBuilder extends StatelessWidget {
  const AppLanguageBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, bool isEnglish) builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        return builder(context, languageCode == 'en');
      },
    );
  }
}
