import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/ab_chart_data_mapper.dart';
import '../mappers/ab_display_mapper.dart';
import '../mappers/ab_tab_table_mapper.dart';
import '../models/chart_data.dart';
import '../models/chart_display_style.dart';
import '../providers/horoscope_ab_provider.dart';
import '../widgets/chart_graha_summary_table.dart';
import '../widgets/south_indian_chart_widget.dart';

/// AB tab — active AB rasi period, rasi chart (ALP + AB), full graha table, and Navamsa chart.
class HoroscopeAbTab extends ConsumerWidget {
  const HoroscopeAbTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    this.showPlanetDegrees = false,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool showPlanetDegrees;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final birthLagnaLongitude = result.lagnamResult.longitude;
        if (birthLagnaLongitude == null) {
          return Center(
            child: Text(
              isEnglish
                  ? 'AB data is not available.'
                  : 'AB தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        final abResult = ref.watch(
          horoscopeAbProvider(
            HoroscopeAbQuery(
              birthDetails: birthDetails,
              eventMoment: eventMoment,
              birthLagnaLongitude: birthLagnaLongitude,
            ),
          ),
        );

        final rasiChartData = AbChartDataMapper.fromHoroscopeResult(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          abResult: abResult,
          isEnglish: isEnglish,
          type: ChartType.rasi,
        );

        if (rasiChartData == null) {
          return Center(
            child: Text(
              isEnglish
                  ? 'AB chart data is not available.'
                  : 'AB சக்கர தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        final hasNavamsa = result.navamsaChart.houses.isNotEmpty;
        final navamsaChartData = hasNavamsa
            ? AbChartDataMapper.fromHoroscopeResult(
                result: result,
                birthDetails: birthDetails,
                eventMoment: eventMoment,
                abResult: abResult,
                isEnglish: isEnglish,
                type: ChartType.navamsa,
              )
            : null;

        final tableRows = AbTabTableMapper.rows(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          abResult: abResult,
        );

        final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
        final statusLine = AbDisplayMapper.statusLine(
          abResult: abResult,
          isEnglish: isEnglish,
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AlpResponsive.pageHorizontalPadding(context),
            12,
            AlpResponsive.pageHorizontalPadding(context),
            AlpFormLayout.sectionGap,
          ),
          children: [
            Text(
              statusLine,
              textAlign: TextAlign.center,
              style: labelFont.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
                ),
                boxShadow: AlpBrandColors.homeCardShadow,
              ),
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
              child: Column(
                children: [
                  SouthIndianChartWidget(
                    data: rasiChartData.copyWithCenterTitle(
                      isEnglish ? 'Rasi Chart' : 'ராசி சக்கரம்',
                    ),
                    useTamil: !isEnglish,
                    showPlanetDegrees: showPlanetDegrees,
                    displayStyle: ChartDisplayStyle.desktopCompact,
                    gradientPlanetName: 'AB',
                  ),
                  if (tableRows.isNotEmpty)
                    ChartGrahaSummaryTable(
                      rows: tableRows,
                      isEnglish: isEnglish,
                      useDesktopStyle: true,
                      seamlessTop: true,
                      gradientPlanetName: 'AB',
                    ),
                ],
              ),
            ),
            if (navamsaChartData != null) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
                  ),
                  boxShadow: AlpBrandColors.homeCardShadow,
                ),
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 12),
                child: SouthIndianChartWidget(
                  data: navamsaChartData.copyWithCenterTitle(
                    isEnglish ? 'Navamsa Chart' : 'நவாம்ச சக்கரம்',
                  ),
                  useTamil: !isEnglish,
                  showPlanetDegrees: showPlanetDegrees,
                  displayStyle: ChartDisplayStyle.desktopCompact,
                  gradientPlanetName: 'AB',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

extension on ChartData {
  ChartData copyWithCenterTitle(String title) {
    return ChartData(
      type: type,
      centerTitle: title,
      centerTitleGradient: centerTitleGradient,
      houses: houses,
    );
  }
}
