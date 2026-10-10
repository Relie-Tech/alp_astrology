import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dashboard/presentation/providers/dashboard_tab_provider.dart';
import '../../features/settings/presentation/controllers/app_language_controller.dart';
import '../../theme/alp_brand_colors.dart';
import '../../theme/alp_typography.dart';

class AlpWebSidebar extends ConsumerWidget {
  const AlpWebSidebar({super.key});

  void _onSelect(BuildContext context, WidgetRef ref, int index) {
    debugPrint('Sidebar clicked: index $index');
    ref.read(dashboardTabProvider.notifier).state = index;
    debugPrint('Updated dashboardTabProvider to $index');
    Navigator.of(context).popUntil((route) {
      debugPrint('popUntil checking route: ${route.settings.name}, isFirst: ${route.isFirst}, isCurrent: ${route.isCurrent}');
      return route.isFirst;
    });
    debugPrint('popUntil completed');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(dashboardTabProvider);
    final isEnglish = appLanguageNotifier.value == 'en';
    final fontStyle = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Container(
      width: 260,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Branding
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: AlpBrandColors.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ALP Astrology',
                    style: AlpTypography.english().copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 16),
          // Navigation Links
          _SidebarItem(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: isEnglish ? 'Dashboard' : 'முகப்பு',
            isSelected: selectedIndex == 0,
            onTap: () => _onSelect(context, ref, 0),
            fontStyle: fontStyle,
          ),
          _SidebarItem(
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            label: isEnglish ? 'Client Management' : 'வாடிக்கையாளர்கள்',
            isSelected: selectedIndex == 1,
            onTap: () => _onSelect(context, ref, 1),
            fontStyle: fontStyle,
          ),
          _SidebarItem(
            icon: Icons.auto_awesome_outlined,
            activeIcon: Icons.auto_awesome,
            label: isEnglish ? 'Horoscope Calculation' : 'ஜாதகம்',
            isSelected: selectedIndex == 2,
            onTap: () => _onSelect(context, ref, 2),
            fontStyle: fontStyle,
          ),
          _SidebarItem(
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month,
            label: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்',
            isSelected: selectedIndex == 3,
            onTap: () => _onSelect(context, ref, 3),
            fontStyle: fontStyle,
          ),
          _SidebarItem(
            icon: Icons.compare_arrows_outlined,
            activeIcon: Icons.compare_arrows,
            label: isEnglish ? 'Transit Data' : 'கோச்சாரம்',
            isSelected: selectedIndex == 4,
            onTap: () => _onSelect(context, ref, 4),
            fontStyle: fontStyle,
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.fontStyle,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final TextStyle fontStyle;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isSelected ? AlpBrandColors.primary : AlpBrandColors.textSecondary;
    final bgColor = widget.isSelected
        ? AlpBrandColors.primary.withValues(alpha: 0.1)
        : (_isHovered ? Colors.grey.withValues(alpha: 0.05) : Colors.transparent);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: _isHovered ? 14 : 12,
            ),
            child: Row(
              children: [
                Icon(widget.isSelected ? widget.activeIcon : widget.icon, color: color, size: 22),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: widget.fontStyle.copyWith(
                      fontSize: 15,
                      fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: widget.isSelected ? AlpBrandColors.primary : AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
