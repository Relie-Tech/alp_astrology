import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../theme/alp_brand_colors.dart';
import 'alp_home_layout_metrics.dart';

/// Home grid tile — white card, gold icon outline (reference mock style).
class AlpMenuCard extends StatefulWidget {
  const AlpMenuCard({
    required this.title,
    required this.icon,
    required this.onTap,
    required this.metrics,
    this.isSelected = false,
    this.isEnglish = false,
    this.accentColor = const Color(0xFFD97706),
    super.key,
  });

  final String title;
  final IconData icon;
  final AlpHomeLayoutMetrics metrics;
  final Future<void> Function() onTap;
  final bool isSelected;
  final bool isEnglish;
  final Color accentColor;

  @override
  State<AlpMenuCard> createState() => _AlpMenuCardState();
}

class _AlpMenuCardState extends State<AlpMenuCard> {
  bool _pressed = false;
  bool _isHovered = false;

  Future<void> _handleTap() async {
    HapticFeedback.lightImpact();
    await widget.onTap();
    if (mounted) {
      setState(() => _pressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = widget.metrics;
    final isSelected = widget.isSelected;
    final accent = widget.accentColor;
    final cardScale = _pressed ? 0.97 : (_isHovered ? 1.02 : 1.0);

    final titleStyle = AlpTypography.forLanguage(isEnglish: widget.isEnglish).copyWith(
      fontSize: metrics.menuFontSize,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: isSelected ? accent : const Color(0xFF1E293B),
    );

    return AnimatedScale(
      scale: cardScale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: InkWell(
            onTap: _handleTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(metrics.cardRadius),
            splashColor: accent.withValues(alpha: 0.12),
            highlightColor: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(metrics.cardRadius),
                border: Border.all(
                  color: isSelected
                      ? accent
                      : (_isHovered
                          ? accent.withValues(alpha: 0.65)
                          : accent.withValues(alpha: 0.22)),
                  width: isSelected ? 1.5 : (_isHovered ? 1.2 : 0.9),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                          spreadRadius: 1,
                        ),
                      ]
                    : (_isHovered 
                        ? [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.20),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : AlpBrandColors.homeCardShadow),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: metrics.cardPaddingH,
                vertical: metrics.cardPaddingV,
              ),
              child: Column(
                children: [
                  Expanded(
                    flex: 11,
                    child: Center(
                      child: SizedBox(
                        width: metrics.iconBoxSize,
                        height: metrics.iconBoxSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.28),
                              width: 1.1,
                            ),
                          ),
                          child: Icon(
                            widget.icon,
                            color: accent,
                            size: metrics.iconSize,
                          ),
                        ),
                      ),
                    ),
                  ),

                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: EdgeInsets.only(top: metrics.iconGap * 0.5),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
