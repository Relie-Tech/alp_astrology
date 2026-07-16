import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../mappers/alp_boundary_display_mapper.dart';

/// ALP pada / rasi period block above the rasi chart.
class HoroscopeAlpInfoPanel extends StatelessWidget {
  const HoroscopeAlpInfoPanel({
    required this.model,
    required this.isEnglish,
    this.showDurationRanges = true,
    super.key,
  });

  final AlpBoundaryCardModel model;
  final bool isEnglish;

  /// When false (free tier), only the ALP nakshatra title is shown.
  final bool showDurationRanges;

  static const Color _panelFill = Color(0xFFFFFFFF);
  static const Color _edgeColor = Color(0xFFE8D5B0);

  @override
  Widget build(BuildContext context) {
    final textFont = AlpTypography.forLanguage(
      isEnglish: isEnglish,
      textStyle: const TextStyle(
        fontFamily: 'Helvetica Neue',
        fontWeight: FontWeight.w400,
      ),
    );

    final titleStyle = AlpTypography.tabular(
      isEnglish: isEnglish,
      textStyle: textFont.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.45,
        color: AlpBrandColors.homeGold,
      ),
    );

    final rangeStyle = AlpTypography.tabular(
      isEnglish: isEnglish,
      textStyle: textFont.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AlpBrandColors.textSecondary,
      ),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: _panelFill,
        border: Border(
          left: BorderSide(color: _edgeColor, width: 2),
          right: BorderSide(color: _edgeColor, width: 2),
          top: BorderSide(color: _edgeColor, width: 2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AlpPeriodBlock(
              title: model.padaSectionTitle,
              rangeLabel: showDurationRanges ? model.padaRangeLabel : null,
              titleStyle: titleStyle,
              rangeStyle: rangeStyle,
            ),
            if (showDurationRanges) ...[
              const SizedBox(height: 12),
              _AlpPeriodBlock(
                title: model.rashiSectionTitle,
                rangeLabel: model.rashiRangeLabel,
                titleStyle: titleStyle,
                rangeStyle: rangeStyle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlpPeriodBlock extends StatelessWidget {
  const _AlpPeriodBlock({
    required this.title,
    required this.rangeLabel,
    required this.titleStyle,
    required this.rangeStyle,
  });

  final String title;
  final String? rangeLabel;
  final TextStyle titleStyle;
  final TextStyle rangeStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle),
        if (rangeLabel != null) ...[
          const SizedBox(height: 4),
          Text(rangeLabel!, style: rangeStyle),
        ],
      ],
    );
  }
}

@Deprecated('Use HoroscopeAlpInfoPanel')
typedef HoroscopeAlpGlassCard = HoroscopeAlpInfoPanel;
