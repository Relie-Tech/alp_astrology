import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/assets/alp_assets.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../location/presentation/providers/countries_provider.dart';
import 'main_dashboard_page.dart';

/// Minimal premium splash — cream background, centred logo and tagline.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Unlock country/state immediately; city DB continues in background.
      ref.read(locationIndexProvider);
      ref.read(locationStartupProvider);
    });
    final delay = kIsWeb
        ? const Duration(milliseconds: 1600)
        : const Duration(milliseconds: 2200);
    Future<void>.delayed(delay, _goHome);
  }

  void _goHome() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainDashboardPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoSize =
        (MediaQuery.sizeOf(context).width * 0.50).clamp(160.0, 210.0);

    return Scaffold(
      backgroundColor: AlpBrandColors.homeCream,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AlpResponsive.pageHorizontalPadding(context),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: logoSize,
                height: logoSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFE2B057),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB45309).withValues(alpha: 0.22),
                      blurRadius: 28,
                      spreadRadius: 2,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(logoSize * 0.02),
                child: ClipOval(
                  child: Transform.scale(
                    scale: 1.42,
                    child: AlpLogoImage(
                      width: logoSize,
                      height: logoSize,
                      errorIconSize: logoSize * 0.48,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Akshaya Lagna Paddhati',
                textAlign: TextAlign.center,
                style: AlpTypography.english().copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AlpBrandColors.homeGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
