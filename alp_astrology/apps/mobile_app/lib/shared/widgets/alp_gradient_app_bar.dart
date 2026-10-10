import 'package:flutter/material.dart';

import '../../features/settings/presentation/controllers/app_language_controller.dart';
import '../../theme/alp_typography.dart';
import '../../theme/alp_brand_colors.dart';
import '../../features/dashboard/presentation/pages/splash_page.dart';

/// Reusable premium gradient app bar for inner pages.
class AlpGradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AlpGradientAppBar({
    required this.title,
    this.actions,
    this.bottom,
    this.showShare = false,
    this.showPrint = false,
    this.onShare,
    this.onPrint,
    super.key,
  });

  final String title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showShare;
  final bool showPrint;
  final VoidCallback? onShare;
  final VoidCallback? onPrint;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        final isEnglish = languageCode == 'en';

        return AppBar(
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.25),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
          actionsIconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            title,
            style: AlpTypography.forLanguage(
              isEnglish: isEnglish,
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          actions: [
            if (showPrint)
              IconButton(
                icon: const Icon(Icons.print_outlined),
                onPressed: onPrint,
                tooltip: 'Print',
              ),
            if (showShare)
              IconButton(
                icon: const Icon(Icons.share_outlined),
                onPressed: onShare,
                tooltip: 'Share',
              ),
            ...?actions,
          ],
          bottom: bottom,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: AlpBrandColors.primaryGradient,
            ),
          ),
        );
      },
    );
  }
}
