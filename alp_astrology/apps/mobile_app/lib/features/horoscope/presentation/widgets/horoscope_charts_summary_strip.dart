import 'package:flutter/material.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../mappers/horoscope_charts_summary_mapper.dart';

/// Centered desktop-style text block above the rasi chart on the சக்கரம் tab.
class HoroscopeChartsSummaryStrip extends StatelessWidget {
  const HoroscopeChartsSummaryStrip({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final lines = HoroscopeChartsSummaryMapper.lines(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
    );
    if (lines.isEmpty) {
      return const SizedBox.shrink();
    }

    final bodyStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AlpBrandColors.textPrimary,
      height: 1.35,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var index = 0; index < lines.length; index++)
            Text(
              lines[index],
              textAlign: TextAlign.center,
              style: index == 0
                  ? bodyStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AlpBrandColors.homeGold,
                    )
                  : bodyStyle,
            ),
        ],
      ),
    );
  }
}
