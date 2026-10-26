import 'dart:ui';
import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_smooth_tab_switcher.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import 'horoscope_rule1_tab.dart';
import 'horoscope_rule2_tab.dart';
import 'horoscope_rule3_tab.dart';
import 'horoscope_rule4_tab.dart';
import 'horoscope_rule5_tab.dart';

typedef _RuleSubOption = ({
  String labelEn,
  String labelTa,
  String shortEn,
  String shortTa,
  String tooltipEn,
  String tooltipTa,
  IconData icon,
  Color themeColor,
});

/// Unified Studio tab combining Rules 1–5
/// with a responsive, multi-row / scrollable pill selector at the top.
class HoroscopeRuleChartsTab extends StatefulWidget {
  const HoroscopeRuleChartsTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    this.initialSubIndex = 0,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final int initialSubIndex;

  @override
  State<HoroscopeRuleChartsTab> createState() => _HoroscopeRuleChartsTabState();
}

class _HoroscopeRuleChartsTabState extends State<HoroscopeRuleChartsTab> {
  late int _selectedSubIndex;
  late final ScrollController _scrollController;
  bool? _isWrapModeOverride;

  @override
  void initState() {
    super.initState();
    _selectedSubIndex = widget.initialSubIndex.clamp(0, 4);
    _scrollController = ScrollController();
    if (_selectedSubIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToIndex(_selectedSubIndex);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToIndex(int index) {
    if (!_scrollController.hasClients) return;
    final targetOffset = (index * 135.0 - 40.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollLeft() {
    if (!_scrollController.hasClients) return;
    final next = (_scrollController.offset - 160.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      next,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _scrollRight() {
    if (!_scrollController.hasClients) return;
    final next = (_scrollController.offset + 160.0).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      next,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Widget _buildPill({
    required int index,
    required _RuleSubOption opt,
    required bool isEnglish,
    bool compact = false,
  }) {
    final isSelected = _selectedSubIndex == index;
    final label = isEnglish
        ? (compact ? opt.shortEn : opt.labelEn)
        : (compact ? opt.shortTa : opt.labelTa);
    final tooltip = isEnglish ? opt.tooltipEn : opt.tooltipTa;

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 300),
      child: InkWell(
        onTap: () {
          if (_selectedSubIndex != index) {
            setState(() => _selectedSubIndex = index);
            _scrollToIndex(index);
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            gradient: isSelected ? AlpBrandColors.homeGoldGradient : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? AlpBrandColors.homeGold
                  : AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
              width: isSelected ? 1.5 : 1.1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                opt.icon,
                size: compact ? 14 : 15,
                color: isSelected ? Colors.white : opt.themeColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AlpTypography.forLanguage(
                  isEnglish: isEnglish,
                  textStyle: TextStyle(
                    fontSize: compact ? 11.5 : 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : AlpBrandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final subOptions = <_RuleSubOption>[
          (
            labelEn: 'Rule 1',
            labelTa: 'விதி 1',
            shortEn: 'Rule 1',
            shortTa: 'விதி 1',
            tooltipEn: 'Rule 1: ALP Rasi Lord Placement & Adhipathyam',
            tooltipTa: 'விதி 1: ALP ராசிநாதன் நிலை & ஆதிபத்யம்',
            icon: Icons.stars_rounded,
            themeColor: const Color(0xFFD97706),
          ),
          (
            labelEn: 'Rule 2',
            labelTa: 'விதி 2',
            shortEn: 'Rule 2',
            shortTa: 'விதி 2',
            tooltipEn: 'Rule 2: ALP Star Lord Placement & Nakshatra',
            tooltipTa: 'விதி 2: ALP புள்ளிநாதன் நிலை & நட்சத்திரம்',
            icon: Icons.auto_awesome_rounded,
            themeColor: const Color(0xFF2563EB),
          ),
          (
            labelEn: 'Rule 3',
            labelTa: 'விதி 3',
            shortEn: 'Rule 3',
            shortTa: 'விதி 3',
            tooltipEn: 'Rule 3: Synergy Between Rasi & Star Lords',
            tooltipTa: 'விதி 3: ராசிநாதன் மற்றும் நட்சத்திரநாதன் தொடர்பு',
            icon: Icons.hub_rounded,
            themeColor: const Color(0xFF7C3AED),
          ),
          (
            labelEn: 'Rule 4',
            labelTa: 'விதி 4',
            shortEn: 'Rule 4',
            shortTa: 'விதி 4',
            tooltipEn: 'Rule 4: Tithi Soonya Rasis & Blocked Houses',
            tooltipTa: 'விதி 4: திதி சூன்ய ராசிகள் மற்றும் முடங்கிய வீடுகள்',
            icon: Icons.block_flipped,
            themeColor: const Color(0xFFDC2626),
          ),
          (
            labelEn: 'Rule 5',
            labelTa: 'விதி 5',
            shortEn: 'Rule 5',
            shortTa: 'விதி 5',
            tooltipEn: 'Rule 5: Planets In ALP 6, 8, 10, 12 Houses & Adhipathyam',
            tooltipTa: 'விதி 5: ALP 6, 8, 10, 12 பாவங்களில் நின்ற கிரகங்கள்',
            icon: Icons.flash_on_rounded,
            themeColor: const Color(0xFF0D9488),
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWideStudio = AlpResponsive.isWideStudio(context);
            final availableWidth = constraints.maxWidth;
            // Default to Wrap mode on desktop studio or whenever width is at least 460px.
            // Wrap mode guarantees that Rules 1 to 5, AB, and ARP are all visible simultaneously.
            final bool useWrapMode =
                _isWrapModeOverride ?? (isWideStudio || availableWidth >= 460);

            final horizontalMargin = isWideStudio
                ? 0.0
                : AlpResponsive.pageHorizontalPadding(context);

            final Widget selectorWidget;

            if (useWrapMode) {
              selectorWidget = Container(
                margin: EdgeInsets.fromLTRB(horizontalMargin, 6, horizontalMargin, 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.75),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: List.generate(
                          subOptions.length,
                          (i) => _buildPill(
                            index: i,
                            opt: subOptions[i],
                            isEnglish: isEnglish,
                            compact: availableWidth < 520,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: isEnglish
                          ? 'Switch to scroll row'
                          : 'ஒற்றை வரிசைக்கு மாற்று',
                      child: InkWell(
                        onTap: () {
                          setState(() => _isWrapModeOverride = false);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _scrollToIndex(_selectedSubIndex);
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.view_carousel_rounded,
                            size: 19,
                            color: AlpBrandColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              // Horizontal Scroll Mode with Left/Right chevrons & mouse dragging
              selectorWidget = Container(
                height: 48,
                margin: EdgeInsets.fromLTRB(horizontalMargin, 6, horizontalMargin, 6),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.75),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 22),
                      color: AlpBrandColors.homeGold,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 36),
                      splashRadius: 18,
                      tooltip: isEnglish ? 'Previous rules' : 'முந்தைய விதிகள்',
                      onPressed: _scrollLeft,
                    ),
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.stylus,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: ListView.separated(
                          controller: _scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: subOptions.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            return _buildPill(
                              index: index,
                              opt: subOptions[index],
                              isEnglish: isEnglish,
                              compact: false,
                            );
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 22),
                      color: AlpBrandColors.homeGold,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 36),
                      splashRadius: 18,
                      tooltip: isEnglish ? 'Next rules' : 'அடுத்த விதிகள்',
                      onPressed: _scrollRight,
                    ),
                    Tooltip(
                      message: isEnglish
                          ? 'Show all rules'
                          : 'அனைத்து விதிகளையும் காட்டு',
                      child: InkWell(
                        onTap: () {
                          setState(() => _isWrapModeOverride = true);
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.grid_view_rounded,
                            size: 19,
                            color: AlpBrandColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                selectorWidget,

                // Content Area displaying the chosen Rule Chart
                Expanded(
                  child: AlpSmoothTabSwitcher(
                    currentIndex: _selectedSubIndex,
                    child: _buildRuleTabAt(_selectedSubIndex),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRuleTabAt(int index) {
    switch (index) {
      case 0:
        return HoroscopeRule1Tab(
          result: widget.result,
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
        );
      case 1:
        return HoroscopeRule2Tab(
          result: widget.result,
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
        );
      case 2:
        return HoroscopeRule3Tab(
          result: widget.result,
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
        );
      case 3:
        return HoroscopeRule4Tab(
          result: widget.result,
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
        );
      case 4:
      default:
        return HoroscopeRule5Tab(
          result: widget.result,
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
        );
    }
  }
}
