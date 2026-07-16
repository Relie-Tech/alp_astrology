import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/rule5_chart_data_mapper.dart';
import '../models/chart_display_style.dart';
import '../widgets/south_indian_chart_widget.dart';

/// Rule5 — planets in ALP bhavas 6/8/10/12 + adhipathyam summary below chart.
class HoroscopeRule5Tab extends StatelessWidget {
  const HoroscopeRule5Tab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final output = Rule5ChartDataMapper.fromHoroscopeResult(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        );

        if (output == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEnglish
                    ? 'Rule 5 chart data is not available.'
                    : 'Rule 5 சக்கர தரவு கிடைக்கவில்லை.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AlpResponsive.pageHorizontalPadding(context),
            12,
            AlpResponsive.pageHorizontalPadding(context),
            AlpFormLayout.sectionGap,
          ),
          children: [
            SouthIndianChartWidget(
              data: output.chartData,
              useTamil: !isEnglish,
              showPlanetDegrees: false,
              displayStyle: ChartDisplayStyle.desktopCompact,
            ),
            if (output.summaries.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
                  ),
                  boxShadow: AlpBrandColors.homeCardShadow,
                ),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isEnglish ? 'Lordship' : 'ஆதிபதியம்',
                      style: labelFont.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AlpBrandColors.homeGold,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final summary in output.summaries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          summary.displayLine(isEnglish: isEnglish),
                          style: labelFont.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
