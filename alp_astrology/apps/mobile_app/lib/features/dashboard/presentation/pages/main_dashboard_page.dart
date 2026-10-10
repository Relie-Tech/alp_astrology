import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../providers/dashboard_tab_provider.dart';
import '../../../../shared/widgets/alp_web_sidebar.dart';
import 'home_page.dart';
import '../../../client_management/presentation/pages/client_list_page.dart';
import '../../../horoscope/presentation/pages/horoscope_birth_form_page.dart';
import '../../../panchangam/presentation/pages/panchangam_page.dart';
import '../../../transit/presentation/pages/transit_data_page.dart';

/// The core layout scaffold for the web/desktop SaaS application.
class MainDashboardPage extends ConsumerStatefulWidget {
  const MainDashboardPage({super.key});

  @override
  ConsumerState<MainDashboardPage> createState() => _MainDashboardPageState();
}

class _MainDashboardPageState extends ConsumerState<MainDashboardPage> {
  void _onNavigate(int index) {
    ref.read(dashboardTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AlpBreakpoints.largeTablet;

    final isEnglish = appLanguageNotifier.value == 'en';
    final fontStyle = AlpTypography.forLanguage(isEnglish: isEnglish);

    final selectedIndex = ref.watch(dashboardTabProvider);
    debugPrint('MainDashboardPage build: selectedIndex = $selectedIndex');

    final Widget bodyContent = AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      child: KeyedSubtree(
        key: ValueKey<int>(selectedIndex),
        child: [
          HomePage(onNavigateToTab: _onNavigate),
          const ClientListPage(),
          const HoroscopeBirthFormPage(),
          const PanchangamPage(),
          const TransitDataPage(),
        ][selectedIndex],
      ),
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AlpBrandColors.background,
        body: Row(
          children: [
            // Persistent Sidebar
            const AlpWebSidebar(),
            // Main Content Area
            Expanded(
              child: bodyContent,
            ),
          ],
        ),
      );
    }

    // Mobile/Tablet View (Bottom Navigation)
    return Scaffold(
      body: bodyContent,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _onNavigate,
        backgroundColor: Colors.white,
        indicatorColor: AlpBrandColors.homeGold.withValues(alpha: 0.15),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: isEnglish ? 'Home' : 'முகப்பு',
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: isEnglish ? 'Clients' : 'வாடிக்கையாளர்',
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome),
            label: isEnglish ? 'Horoscope' : 'ஜாதகம்',
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: isEnglish ? 'Almanac' : 'பஞ்சாங்கம்',
          ),
        ],
      ),
    );
  }
}

