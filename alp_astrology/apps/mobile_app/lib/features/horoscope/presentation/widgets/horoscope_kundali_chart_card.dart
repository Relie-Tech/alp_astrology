import 'package:flutter/material.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/chart_data_mapper.dart';
import '../models/chart_data.dart';
import '../models/chart_display_style.dart';
import 'south_indian_chart_widget.dart';

/// Desktop-style rasi chart (no colored cells).
class HoroscopeKundaliChartCard extends StatelessWidget {
  const HoroscopeKundaliChartCard({
    required this.result,
    required this.isEnglish,
    this.birthDetails,
    this.eventMoment,
    this.alpLongitude,
    this.showPlanetDegrees = true,
    this.centerTitle,
    super.key,
  });

  final HoroscopeResult result;
  final bool isEnglish;
  final BirthDetails? birthDetails;
  final DateTime? eventMoment;
  final double? alpLongitude;
  final bool showPlanetDegrees;
  final String? centerTitle;

  @override
  Widget build(BuildContext context) {
    final baseChart = ChartDataMapper.fromHoroscopeResult(
      result,
      type: ChartType.rasi,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      alpLongitude: alpLongitude,
      showSoonya: showPlanetDegrees,
    );
    final chartData = ChartData(
      type: baseChart.type,
      centerTitle: centerTitle ?? 'V1 Rashi Chart',
      houses: baseChart.houses,
    );

    return SouthIndianChartWidget(
      data: chartData,
      useTamil: !isEnglish,
      showPlanetDegrees: showPlanetDegrees,
      displayStyle: ChartDisplayStyle.desktopCompact,
    );
  }
}
