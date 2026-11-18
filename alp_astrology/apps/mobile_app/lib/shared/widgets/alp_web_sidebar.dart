import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/dashboard/presentation/providers/dashboard_tab_provider.dart';
import '../../features/settings/presentation/controllers/app_language_controller.dart';
import '../../theme/alp_brand_colors.dart';
import '../../theme/alp_typography.dart';
import '../assets/alp_assets.dart';
import '../utils/pwa_install_helper.dart';

class AlpWebSidebar extends ConsumerWidget {
  const AlpWebSidebar({
    super.key,
    this.onToggleCollapse,
  });

  final VoidCallback? onToggleCollapse;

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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Row(
              children: [
                const AlpLogoImage(
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ALP Astrology',
                        style: AlpTypography.english().copyWith(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: AlpBrandColors.textPrimary,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Text(
                        'Akshaya Lagna Paddhati',
                        style: AlpTypography.english().copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AlpBrandColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (onToggleCollapse != null)
                  IconButton(
                    tooltip: isEnglish ? 'Collapse sidebar' : 'மெனுவை மறைக்க',
                    icon: const Icon(
                      Icons.menu_open_rounded,
                      color: Color(0xFF64748B),
                      size: 20,
                    ),
                    onPressed: onToggleCollapse,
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
          const Spacer(),
          if (kIsWeb && !isPwaInstalled())
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AlpBrandColors.primary.withValues(alpha: 0.08),
                      AlpBrandColors.homeGold.withValues(alpha: 0.15),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AlpBrandColors.homeGoldBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.download_for_offline_rounded, color: AlpBrandColors.homeGold, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isEnglish ? 'Install App' : 'சாப்ட்வேராக நிறுவுக',
                            style: fontStyle.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AlpBrandColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isEnglish
                          ? 'Run fullscreen as native desktop app'
                          : 'பிரவுசர் இன்றி கணினியில் வேகமாக இயங்கும்',
                      style: fontStyle.copyWith(
                        fontSize: 11,
                        color: AlpBrandColors.textSecondary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: triggerPwaInstall,
                      icon: const Icon(Icons.install_desktop_rounded, size: 16),
                      label: Text(isEnglish ? 'Install' : 'நிறுவுக'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AlpBrandColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ),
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
