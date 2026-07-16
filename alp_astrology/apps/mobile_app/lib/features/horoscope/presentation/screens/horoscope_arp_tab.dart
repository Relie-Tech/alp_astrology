import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/arp_chart_data_mapper.dart';
import '../mappers/arp_display_mapper.dart';
import '../mappers/arp_tab_table_mapper.dart';
import '../models/chart_data.dart';
import '../models/chart_display_style.dart';
import '../providers/horoscope_arp_provider.dart';
import '../widgets/chart_graha_summary_table.dart';
import '../widgets/horoscope_chart_meta_strips.dart';
import '../widgets/south_indian_chart_widget.dart';

/// ARP tab — age + ARP nakshatra, rasi chart (ALP + ARP), graha table, Hora/Dasha.
class HoroscopeArpTab extends ConsumerWidget {
  const HoroscopeArpTab({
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

  static const _ageService = AgeCalculationService();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final moonLongitude = _moonLongitude(result);
        if (moonLongitude == null) {
          return Center(
            child: Text(
              isEnglish
                  ? 'ARP data is not available.'
                  : 'ARP தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        final arpResult = ref.watch(
          horoscopeArpProvider(
            HoroscopeArpQuery(
              birthDetails: birthDetails,
              eventMoment: eventMoment,
              birthMoonLongitude: moonLongitude,
            ),
          ),
        );

        final chartData = ArpChartDataMapper.fromHoroscopeResult(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          arpResult: arpResult,
          isEnglish: isEnglish,
        );

        if (chartData == null) {
          return Center(
            child: Text(
              isEnglish
                  ? 'ARP chart data is not available.'
                  : 'ARP சக்கர தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        final tableRows = ArpTabTableMapper.rows(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          arpResult: arpResult,
        );

        final age = _ageService.calculate(
          birthDateTime: birthDetails.dateTimeOfBirth,
          currentDateTime: eventMoment,
        );
        final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
        final statusLine = ArpDisplayMapper.statusLine(
          age: age,
          arpResult: arpResult,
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
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                    child: SouthIndianChartWidget(
                      data: chartData.copyWithCenterTitle(
                        isEnglish ? 'Rasi Chart' : 'ராசி சக்கரம்',
                      ),
                      useTamil: !isEnglish,
                      showPlanetDegrees: showPlanetDegrees,
                      displayStyle: ChartDisplayStyle.desktopCompact,
                      gradientPlanetName: 'ARP',
                    ),
                  ),
                  if (tableRows.isNotEmpty)
                    ChartGrahaSummaryTable(
                      rows: tableRows,
                      isEnglish: isEnglish,
                      useDesktopStyle: true,
                      seamlessTop: true,
                      gradientPlanetName: 'ARP',
                    ),
                  HoroscopeChartMetaStrips(
                    result: result,
                    birthDetails: birthDetails,
                    eventMoment: eventMoment,
                    isEnglish: isEnglish,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static double? _moonLongitude(HoroscopeResult result) {
    for (final planet in result.planetResult.positions) {
      if (planet.planetName == 'Moon' && planet.longitude != null) {
        return planet.longitude;
      }
    }
    return null;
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
