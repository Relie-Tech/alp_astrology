import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_language_builder.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/chart_data_mapper.dart';
import '../mappers/chart_graha_table_mapper.dart';
import '../models/chart_display_style.dart';
import '../models/chart_data.dart';
import '../widgets/chart_graha_summary_table.dart';
import '../widgets/horoscope_alp_boundary_section.dart';
import '../widgets/horoscope_alp_dasha_strip.dart';
import '../widgets/horoscope_chart_meta_strips.dart';
import '../widgets/horoscope_kundali_chart_card.dart';
import '../widgets/south_indian_chart_widget.dart';

/// Rasi and Navamsa South Indian chart sections.
class HoroscopeChartSection extends StatelessWidget {
  const HoroscopeChartSection({
    required this.result,
    this.birthDetails,
    this.eventMoment,
    this.alpLongitude,
    this.showRasiPlanetDegrees = true,
    this.useDesktopRasiChart = false,
    this.showAlpDurationRanges = true,
    this.showAlpBoundarySection = false,
    this.onDashaTap,
    this.onAlpDashaTap,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails? birthDetails;
  final DateTime? eventMoment;

  /// When set, chart/table place ALP at this sidereal longitude.
  final double? alpLongitude;
  final VoidCallback? onDashaTap;
  final VoidCallback? onAlpDashaTap;

  /// When false, degrees inside the rasi chart cells are hidden (free tier).
  final bool showRasiPlanetDegrees;

  /// Desktop compact layout for the rasi chart (சக்கரம் tab).
  final bool useDesktopRasiChart;

  /// When false (free tier), ALP panel shows nakshatra only — no period dates.
  final bool showAlpDurationRanges;

  /// When false, omits the duplicate boxy ALP period section above the chart.
  final bool showAlpBoundarySection;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final useTamil = !isEnglish;
        final hasRasi = result.rasiChart.houses.isNotEmpty;
        final hasNavamsa = result.navamsaChart.houses.isNotEmpty;
        final showAlpProgressUi =
            birthDetails != null && eventMoment != null && alpLongitude == null;

        if (!hasRasi && !hasNavamsa) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEnglish
                    ? 'Chart data is not available.'
                    : 'சக்கர தரவு கிடைக்கவில்லை.',
              ),
            ),
          );
        }

        final rows = ChartGrahaTableMapper.chartRows(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          alpLongitude: alpLongitude,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasRasi) ...[
              if (useDesktopRasiChart) ...[
                if (showAlpProgressUi && showAlpBoundarySection)
                  HoroscopeAlpBoundarySection(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    showDurationRanges: showAlpDurationRanges,
                  ),
                HoroscopeKundaliChartCard(
                  result: result,
                  isEnglish: isEnglish,
                  birthDetails: birthDetails,
                  eventMoment: eventMoment,
                  alpLongitude: alpLongitude,
                  showPlanetDegrees: showRasiPlanetDegrees,
                ),
                if (showAlpProgressUi) ...[
                  HoroscopeAlpDashaStrip(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    onTap: onAlpDashaTap,
                  ),
                  HoroscopeChartMetaStrips(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    onDashaTap: onDashaTap,
                  ),
                ],
              ] else ...[
                if (showAlpProgressUi && showAlpBoundarySection) ...[
                  HoroscopeAlpBoundarySection(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    showDurationRanges: showAlpDurationRanges,
                  ),
                  const SizedBox(height: 8),
                ],
                _SouthIndianChartCard(
                  title: isEnglish ? 'Rasi Chart' : 'ராசி சக்கரம்',
                  chartData: ChartDataMapper.fromHoroscopeResult(
                    result,
                    type: ChartType.rasi,
                    birthDetails: birthDetails,
                    eventMoment: eventMoment,
                    alpLongitude: alpLongitude,
                    showSoonya: showRasiPlanetDegrees,
                  ),
                  useTamil: useTamil,
                  showPlanetDegrees: showRasiPlanetDegrees,
                ),
                if (showAlpProgressUi) ...[
                  const SizedBox(height: 8),
                  HoroscopeAlpDashaStrip(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    onTap: onAlpDashaTap,
                  ),
                  HoroscopeChartMetaStrips(
                    result: result,
                    birthDetails: birthDetails!,
                    eventMoment: eventMoment!,
                    isEnglish: isEnglish,
                    onDashaTap: onDashaTap,
                  ),
                ],
              ],
              if (rows.isNotEmpty) ...[
                if (!useDesktopRasiChart) const SizedBox(height: 16),
                ChartGrahaSummaryTable(
                  rows: rows,
                  isEnglish: isEnglish,
                  useDesktopStyle: useDesktopRasiChart,
                  seamlessTop: useDesktopRasiChart,
                ),
              ],
              if (hasNavamsa && showRasiPlanetDegrees) const SizedBox(height: 16),
            ],
            if (hasNavamsa && showRasiPlanetDegrees)
              _SouthIndianChartCard(
                chartData: ChartDataMapper.fromHoroscopeResult(
                  result,
                  type: ChartType.navamsa,
                  birthDetails: birthDetails,
                  eventMoment: eventMoment,
                  alpLongitude: alpLongitude,
                  centerTitle:
                      isEnglish ? 'Navamsa Chart' : 'நவாம்சம்',
                ),
                useTamil: useTamil,
                showPlanetDegrees: showRasiPlanetDegrees,
                displayStyle: useDesktopRasiChart
                    ? ChartDisplayStyle.desktopCompact
                    : ChartDisplayStyle.standard,
              ),
          ],
        );
      },
    );
  }
}

class _SouthIndianChartCard extends StatelessWidget {
  const _SouthIndianChartCard({
    this.title,
    required this.chartData,
    required this.useTamil,
    this.showPlanetDegrees = true,
    this.displayStyle = ChartDisplayStyle.standard,
  });

  final String? title;
  final ChartData chartData;
  final bool useTamil;
  final bool showPlanetDegrees;
  final ChartDisplayStyle displayStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasTitle = title != null && title!.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.none,
      color: Colors.transparent,
      shadowColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, hasTitle ? 8 : 4, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasTitle) ...[
              Text(
                title!,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
            ],
            SouthIndianChartWidget(
              data: chartData,
              useTamil: useTamil,
              showPlanetDegrees: showPlanetDegrees,
              displayStyle: displayStyle,
            ),
          ],
        ),
      ),
    );
  }
}

