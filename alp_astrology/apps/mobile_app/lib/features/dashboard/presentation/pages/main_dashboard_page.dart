import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/app_update_service.dart';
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
  DateTime? _lastBackPressed;
  bool _isSidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppUpdateService.checkForUpdate();
    });
  }

  void _onNavigate(int index) {
    ref.read(dashboardTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AlpBreakpoints.showDesktopSidebar(width);

    final isEnglish = appLanguageNotifier.value == 'en';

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
      if (_isSidebarCollapsed) {
        return Scaffold(
          backgroundColor: AlpBrandColors.background,
          body: Stack(
            children: [
              bodyContent,
              Positioned(
                top: 14,
                left: 14,
                child: Material(
                  elevation: 4,
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: isEnglish ? 'Show Menu' : 'மெனுவைக் காட்டு',
                    icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E1B4B), size: 20),
                    onPressed: () => setState(() => _isSidebarCollapsed = false),
                  ),
                ),
              ),
            ],
          ),
        );
      }
      return Scaffold(
        backgroundColor: AlpBrandColors.background,
        body: Row(
          children: [
            // Persistent Sidebar with collapse toggle
            AlpWebSidebar(
              onToggleCollapse: () => setState(() => _isSidebarCollapsed = true),
            ),
            // Main Content Area
            Expanded(
              child: bodyContent,
            ),
          ],
        ),
      );
    }

    // Mobile/Tablet View (Floating Center-Action Bottom Navigation with PopScope)
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // If user is on an inner tab, navigate back to Home tab first
        if (selectedIndex != 0) {
          _onNavigate(0);
          return;
        }

        // If already on Home tab, require a second back press within 2 seconds to exit
        final now = DateTime.now();
        if (_lastBackPressed == null ||
            now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEnglish
                    ? 'Press back again to exit'
                    : 'வெளியேற மீண்டும் அழுத்தவும்',
                textAlign: TextAlign.center,
              ),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.only(bottom: 80, left: 40, right: 40),
            ),
          );
          return;
        }

        // Second press -> cleanly exit app
        SystemNavigator.pop();
      },
      child: Scaffold(
        drawer: const Drawer(
          child: AlpWebSidebar(),
        ),
        body: bodyContent,
        bottomNavigationBar: _AlpCenterActionBottomBar(
          selectedIndex: selectedIndex,
          onTap: _onNavigate,
          isEnglish: isEnglish,
        ),
      ),
    );
  }
}

class _AlpCenterActionBottomBar extends StatelessWidget {
  const _AlpCenterActionBottomBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isEnglish,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.dashboard_outlined,
                selectedIcon: Icons.dashboard,
                label: isEnglish ? 'Home' : 'முகப்பு',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.people_outline,
                selectedIcon: Icons.people,
                label: isEnglish ? 'Clients' : 'வாடிக்கையாளர்',
              ),
              // Center Raised Action Button: Horoscope (ஜாதகம்)
              _buildCenterButton(),
              _buildNavItem(
                index: 3,
                icon: Icons.calendar_month_outlined,
                selectedIcon: Icons.calendar_month,
                label: isEnglish ? 'Almanac' : 'பஞ்சாங்கம்',
              ),
              _buildNavItem(
                index: 4,
                icon: Icons.public_outlined,
                selectedIcon: Icons.public,
                label: isEnglish ? 'Transit' : 'கோச்சாரம்',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterButton() {
    final isSelected = selectedIndex == 2;
    return SizedBox(
      width: 64,
      height: 68,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          onTap(2);
        },
        behavior: HitTestBehavior.opaque,
        child: OverflowBox(
          maxHeight: 92,
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFBBF24), // Surya Golden Glow
                      Color(0xFFD97706), // Royal Amber
                      Color(0xFFB45309), // Deep Saffron
                    ],
                  ),
                  border: Border.all(
                    color: isSelected ? Colors.white : const Color(0xFFFEF3C7),
                    width: 2.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.45),
                      blurRadius: 16,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                isEnglish ? 'Horoscope' : 'ஜாதகம்',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? const Color(0xFFD97706) : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap(index);
        },
        borderRadius: BorderRadius.circular(16),
        splashColor: const Color(0xFFD97706).withValues(alpha: 0.1),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected ? const Color(0xFFD97706) : const Color(0xFF64748B),
                size: 22,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFFD97706) : const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


