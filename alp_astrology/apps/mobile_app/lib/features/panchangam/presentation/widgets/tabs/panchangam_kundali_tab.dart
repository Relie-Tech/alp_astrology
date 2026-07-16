import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../horoscope/presentation/mappers/chart_data_mapper.dart';
import '../../../../horoscope/presentation/mappers/planet_details_mapper.dart';
import '../../../../horoscope/presentation/models/chart_data.dart';
import '../../../../horoscope/presentation/widgets/south_indian_chart_widget.dart';
import '../../mappers/panchangam_transit_mapper.dart';
import '../../providers/panchangam_kundali_provider.dart';
import '../panchangam_planet_positions_list.dart';

/// Kundali tab: South Indian rasi chart and graha positions for the selected day.
class PanchangamKundaliTab extends ConsumerWidget {
  const PanchangamKundaliTab({
    required this.selectedDate,
    required this.isEnglish,
    super.key,
  });

  final DateTime selectedDate;
  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateKey = panchangamKundaliDateKey(selectedDate);
    final resultAsync = ref.watch(panchangamKundaliProvider(dateKey));

    return resultAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AlpBrandColors.homeGold),
            const SizedBox(height: 16),
            Text(
              isEnglish
                  ? 'Calculating kundali…'
                  : 'குண்டலி கணக்கிடப்படுகிறது…',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            isEnglish
                ? 'Unable to calculate kundali: $error'
                : 'குண்டலி கணக்கிட முடியவில்லை: $error',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: AlpBrandColors.textSecondary),
          ),
        ),
      ),
      data: (result) {
        final baseChart = ChartDataMapper.fromHoroscopeResult(
          result,
          type: ChartType.rasi,
        );
        final chartData = ChartData(
          type: baseChart.type,
          centerTitle: isEnglish ? 'Rasi Chart' : 'ராசி சக்கரம்',
          houses: baseChart.houses,
        );
        final rows = PlanetDetailsMapper.fromHoroscopeResult(result);

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AlpFormLayout.pageH,
            8,
            AlpFormLayout.pageH,
            AlpFormLayout.sectionGap,
          ),
          children: [
            _ReferencePlaceChip(isEnglish: isEnglish),
            const SizedBox(height: 10),
            _RasiChartCard(
              chartData: chartData,
              isEnglish: isEnglish,
            ),
            const SizedBox(height: 14),
            PanchangamPlanetPositionsList(
              rows: rows,
              isEnglish: isEnglish,
            ),
          ],
        );
      },
    );
  }
}

class _ReferencePlaceChip extends StatelessWidget {
  const _ReferencePlaceChip({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final place = isEnglish
        ? '${PanchangamTransitMapper.defaultCity}, '
            '${PanchangamTransitMapper.defaultState}'
        : '${PanchangamTransitMapper.defaultCity}, '
            'தமிழ்நாடு';
    final timeLabel = isEnglish ? '6:00 AM' : 'காலை 6:00';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 16,
            color: AlpBrandColors.homeGold,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isEnglish
                  ? '$place · $timeLabel reference'
                  : '$place · $timeLabel குறிப்பு நேரம்',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RasiChartCard extends StatelessWidget {
  const _RasiChartCard({
    required this.chartData,
    required this.isEnglish,
  });

  final ChartData chartData;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isEnglish ? 'RASI CHART' : 'ராசி சக்கரம்',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AlpBrandColors.homeGold,
            ),
          ),
          const SizedBox(height: 12),
          SouthIndianChartWidget(
            data: chartData,
            useTamil: !isEnglish,
          ),
        ],
      ),
    );
  }
}
