import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/rule4_chart_data_mapper.dart';
import '../models/chart_display_style.dart';
import '../widgets/south_indian_chart_widget.dart';

/// Rule4 — red bhavas 6/8/10/12 + their adhipathis at birth positions.
class HoroscopeRule4Tab extends StatelessWidget {
  const HoroscopeRule4Tab({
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
        final chartData = Rule4ChartDataMapper.fromHoroscopeResult(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        );

        if (chartData == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEnglish
                    ? 'Rule 4 chart data is not available.'
                    : 'Rule 4 சக்கர தரவு கிடைக்கவில்லை.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AlpResponsive.pageHorizontalPadding(context),
            12,
            AlpResponsive.pageHorizontalPadding(context),
            AlpFormLayout.sectionGap,
          ),
          children: [
            SouthIndianChartWidget(
              data: chartData,
              useTamil: !isEnglish,
              showPlanetDegrees: false,
              displayStyle: ChartDisplayStyle.desktopCompact,
            ),
          ],
        );
      },
    );
  }
}
