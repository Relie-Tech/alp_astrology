import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../about/presentation/pages/inventor_concept_page.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../../horoscope/presentation/pages/horoscope_birth_form_page.dart';
import '../../../panchangam/presentation/pages/panchangam_page.dart';
import '../../../prasannam/presentation/pages/prasannam_form_page.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../../settings/presentation/pages/preferences_page.dart';
import '../../../settings/presentation/pages/privacy_policy_page.dart';
import '../../../transit/presentation/pages/transit_data_page.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/paid_feature_gate_page.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../models/home_menu_item.dart';
import '../widgets/alp_home_header.dart';
import '../widgets/alp_home_menu_grid.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../widgets/alp_home_welcome.dart';

/// ALP Astrology premium home screen.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _selectedMenuId;

  Future<void> _onMenuTap(HomeMenuItem item) async {
    setState(() => _selectedMenuId = item.id);

    // Brief pause so gradient + press animation is visible before navigation.
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) {
      return;
    }

    final isEnglish = appLanguageNotifier.value == 'en';
    final isPaid = isPaidVersionNotifier.value;

    if (item.id == 'alp_marriage' && !isPaid) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PaidFeatureGatePage(
            titleEnglish: item.titleEnglish,
            titleTamil: item.titleTamil,
          ),
        ),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'horoscope') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const HoroscopeBirthFormPage(),
        ),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'prasannam') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const PrasannamFormPage(),
        ),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'transit') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const TransitDataPage(),
        ),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'panchangam') {
      if (!isPaid) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PaidFeatureGatePage(
              titleEnglish: item.titleEnglish,
              titleTamil: item.titleTamil,
            ),
          ),
        );
        if (mounted) {
          setState(() => _selectedMenuId = null);
        }
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PanchangamPage()),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'preferences') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PreferencesPage()),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'about_method') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const InventorConceptPage()),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'purchase') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PurchasePage()),
      );
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnglish
              ? '${item.titleEnglish} — Coming soon'
              : '${item.titleTamil} — விரைவில்',
          style: AlpTypography.forLanguage(isEnglish: isEnglish),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
    if (mounted) {
      setState(() => _selectedMenuId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AlpBrandColors.homeCream,
      body: AlpResponsiveScreen(
        top: false,
        child: Column(
          children: [
            const AlpHomeHeader(),
            Expanded(
              child: ColoredBox(
                color: AlpBrandColors.homeCream,
                child: Stack(
                  children: [
                    const AlpScreenWatermark(alignment: Alignment(0, -0.55)),
                    ValueListenableBuilder<String>(
                      valueListenable: appLanguageNotifier,
                      builder: (context, languageCode, _) {
                        final isEnglish = languageCode == 'en';
                        final privacyText = isEnglish
                            ? 'Privacy Policy'
                            : 'தனியுரிமை கொள்கை';
                        final pageH =
                            AlpResponsive.pageHorizontalPadding(context);

                        return CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(pageH, 4, pageH, 0),
                              sliver: SliverToBoxAdapter(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: AlpResponsive.contentMaxWidth(context),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AlpHomeWelcome(isEnglish: isEnglish),
                                        AlpHomeMenuGrid(
                                          items: kAlpHomeMenuItems,
                                          selectedId: _selectedMenuId,
                                          onItemTap: _onMenuTap,
                                          languageCode: languageCode,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: Padding(
                                padding:
                                    EdgeInsets.fromLTRB(pageH, 28, pageH, 20),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const PrivacyPolicyPage(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      privacyText,
                                      style: AlpTypography.forLanguage(
                                        isEnglish: isEnglish,
                                      ).copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AlpBrandColors.homeGoldLight,
                                        decoration: TextDecoration.underline,
                                        decorationColor:
                                            AlpBrandColors.homeGoldBorder,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
