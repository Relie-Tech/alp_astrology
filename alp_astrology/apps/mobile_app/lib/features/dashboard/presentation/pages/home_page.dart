import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../about/presentation/pages/inventor_concept_page.dart';
import '../../../client_management/presentation/pages/client_list_page.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../../horoscope/presentation/pages/horoscope_birth_form_page.dart';
import '../../../panchangam/presentation/pages/panchangam_page.dart';
import '../../../prasannam/presentation/pages/prasannam_form_page.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../../settings/presentation/pages/preferences_page.dart';
import '../../../settings/presentation/pages/privacy_policy_page.dart';
import '../../../transit/presentation/pages/transit_data_page.dart';
import '../../../training_videos/presentation/pages/training_videos_page.dart';
import '../../../../shared/assets/alp_assets.dart';
import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/paid_feature_gate_page.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../models/home_menu_item.dart';
import '../widgets/alp_home_header.dart';
import '../widgets/alp_home_menu_grid.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../widgets/alp_home_welcome.dart';
import '../widgets/alp_cloud_sync_card.dart';

/// ALP Astrology premium home screen.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onNavigateToTab});

  final ValueChanged<int>? onNavigateToTab;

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

    if (item.routeId == 'clients') {
      if (widget.onNavigateToTab != null) {
        widget.onNavigateToTab!(1);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ClientListPage()),
        );
      }
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'horoscope') {
      if (widget.onNavigateToTab != null) {
        widget.onNavigateToTab!(2);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const HoroscopeBirthFormPage(),
          ),
        );
      }
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'prasannam') {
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
      if (widget.onNavigateToTab != null) {
        widget.onNavigateToTab!(4);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const TransitDataPage(),
          ),
        );
      }
      if (mounted) {
        setState(() => _selectedMenuId = null);
      }
      return;
    }

    if (item.routeId == 'panchangam') {
      if (widget.onNavigateToTab != null) {
        widget.onNavigateToTab!(3);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PanchangamPage()),
        );
      }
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

    if (item.routeId == 'training_videos') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TrainingVideosPage()),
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

  Widget _buildDesktopDashboard(BuildContext context, bool isEnglish, String languageCode) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const AlpLogoImage(
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                errorIconSize: 32,
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish ? 'Welcome to Akshaya Lagna Paddhati' : 'அட்சய லக்ன பத்ததிக்கு வரவேற்கிறோம்',
                      style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AlpBrandColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const AlpCloudSyncCard(compact: true),
            ],
          ),
          const SizedBox(height: 48),
          Text(
            isEnglish ? 'Quick Actions' : 'விரைவான செயல்பாடுகள்',
            style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _QuickActionButton(
                icon: Icons.auto_awesome,
                label: isEnglish ? 'New Horoscope' : 'புதிய ஜாதகம்',
                isEnglish: isEnglish,
                color: AlpBrandColors.primary,
                onTap: () => widget.onNavigateToTab?.call(2),
              ),
              const SizedBox(width: 16),
              _QuickActionButton(
                icon: Icons.people_outline,
                label: isEnglish ? 'Manage Clients' : 'வாடிக்கையாளர்',
                isEnglish: isEnglish,
                color: Colors.blue.shade700,
                onTap: () => widget.onNavigateToTab?.call(1),
              ),
              const SizedBox(width: 16),
              _QuickActionButton(
                icon: Icons.calendar_month,
                label: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்',
                isEnglish: isEnglish,
                color: Colors.teal.shade700,
                onTap: () => widget.onNavigateToTab?.call(3),
              ),
            ],
          ),
          const SizedBox(height: 48),
          Text(
            isEnglish ? 'Key Features' : 'முக்கிய அம்சங்கள்',
            style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: AlpHomeMenuGrid(
                items: kAlpHomeMenuItems,
                selectedId: _selectedMenuId,
                onItemTap: _onMenuTap,
                languageCode: languageCode,
              ),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildMobileDashboard(BuildContext context, bool isEnglish, String languageCode) {
    final privacyText = isEnglish ? 'Privacy Policy' : 'தனியுரிமை கொள்கை';
    final pageH = AlpResponsive.pageHorizontalPadding(context);
    
    return AlpResponsiveScreen(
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
                  CustomScrollView(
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
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 4.0, bottom: 2.0),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: AlpHomeWelcome(isEnglish: isEnglish),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AlpBreakpoints.showDesktopSidebar(width);

    return Scaffold(
      backgroundColor: isDesktop ? Colors.transparent : AlpBrandColors.homeCream,
      body: ValueListenableBuilder<String>(
        valueListenable: appLanguageNotifier,
        builder: (context, languageCode, _) {
          final isEnglish = languageCode == 'en';
          
          if (isDesktop) {
            return _buildDesktopDashboard(context, isEnglish, languageCode);
          }
          return _buildMobileDashboard(context, isEnglish, languageCode);
        },
      ),
    );
  }
}

class _QuickActionButton extends StatefulWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.isEnglish,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isEnglish;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            transform: Matrix4.diagonal3Values(
              _isHovered ? 1.02 : 1.0,
              _isHovered ? 1.02 : 1.0,
              1.0,
            ),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.color.withValues(alpha: _isHovered ? 0.3 : 0.05)),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: _isHovered ? 0.1 : 0.02),
                  blurRadius: _isHovered ? 12 : 8,
                  offset: Offset(0, _isHovered ? 6 : 4),
                )
              ],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: _isHovered ? 0.15 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.label,
                    style: AlpTypography.forLanguage(isEnglish: widget.isEnglish).copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios, 
                  size: 14, 
                  color: _isHovered ? widget.color : AlpBrandColors.textSecondary.withValues(alpha: 0.5)
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
