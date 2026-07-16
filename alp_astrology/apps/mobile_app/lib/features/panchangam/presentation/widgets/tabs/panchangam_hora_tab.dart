import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../mappers/panchangam_transit_mapper.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../../utils/panchangam_timing_utils.dart';
import '../panchangam_clock_builder.dart';
import '../panchangam_info_tile.dart';
import '../panchangam_skeleton.dart';
import '../planet_icon_badge.dart';

/// Hora timetable for the selected Panchangam day.
class PanchangamHoraTab extends ConsumerWidget {
  const PanchangamHoraTab({
    required this.selectedDate,
    required this.isEnglish,
    super.key,
  });

  final DateTime selectedDate;
  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<String>(
      valueListenable: horaFormulaNotifier,
      builder: (context, formula, _) {
        return ValueListenableBuilder<String>(
          valueListenable: sunriseMethodNotifier,
          builder: (context, sunriseMethod, __) {
            final timingsKey = panchangamTimingsKey(
              selectedDate: selectedDate,
              formula: formula,
              sunriseMethod: sunriseMethod,
            );
            final horaAsync = ref.watch(panchangamHoraProvider(timingsKey));

            return horaAsync.when(
              loading: () => const PanchangamHoraSkeleton(),
              error: (error, _) => _ErrorState(
                isEnglish: isEnglish,
                message: error.toString(),
              ),
              data: (result) => PanchangamClockBuilder(
                builder: (context, tick) => _HoraContent(
                  result: result,
                  selectedDate: selectedDate,
                  isEnglish: isEnglish,
                  formula: formula,
                  clockTick: tick,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HoraContent extends StatelessWidget {
  const _HoraContent({
    required this.result,
    required this.selectedDate,
    required this.isEnglish,
    required this.formula,
    required this.clockTick,
  });

  final HoraCalculationResult result;
  final DateTime selectedDate;
  final bool isEnglish;
  final String formula;
  final DateTime clockTick;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');
    final riseSet = result.riseSet;
    final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
      PanchangamTransitMapper.defaultTimezone,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        8,
        AlpFormLayout.pageH,
        AlpFormLayout.sectionGap,
      ),
      children: [
        _SunTimesStrip(
          isEnglish: isEnglish,
          sunrise: timeFormat.format(riseSet.sunrise),
          sunset: timeFormat.format(riseSet.sunset),
        ),
        const SizedBox(height: 12),
        PanchangamSectionHeader(
          title: isEnglish ? 'Day Hora' : 'பகல் ஹோரை',
        ),
        for (var index = 0; index < result.dayHoras.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index < result.dayHoras.length - 1 ? 8 : 0,
            ),
            child: _HoraSlotCard(
              slot: result.dayHoras[index],
              isEnglish: isEnglish,
              timeFormat: timeFormat,
              isActive: PanchangamTimingUtils.isActiveHoraSlot(
                result: result,
                riseSet: riseSet,
                slot: result.dayHoras[index],
                timezoneOffsetHours: timezoneOffset,
                referenceNow: clockTick,
              ),
            ),
          ),
        const SizedBox(height: AlpFormLayout.fieldGap),
        PanchangamSectionHeader(
          title: isEnglish ? 'Night Hora' : 'இரவு ஹோரை',
        ),
        for (var index = 0; index < result.nightHoras.length; index++)
          Padding(
            padding: EdgeInsets.only(
              bottom: index < result.nightHoras.length - 1 ? 8 : 0,
            ),
            child: _HoraSlotCard(
              slot: result.nightHoras[index],
              isEnglish: isEnglish,
              timeFormat: timeFormat,
              isActive: PanchangamTimingUtils.isActiveHoraSlot(
                result: result,
                riseSet: riseSet,
                slot: result.nightHoras[index],
                timezoneOffsetHours: timezoneOffset,
                referenceNow: clockTick,
              ),
            ),
          ),
        if (formula == 'sunrise_to_sunrise') ...[
          const SizedBox(height: 10),
          Text(
            isEnglish
                ? '24 equal horas from sunrise to next sunrise'
                : 'சூரிய உதயம் முதல் அடுத்த உதயம் வரை 24 சம ஹோரைகள்',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AlpBrandColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _SunTimesStrip extends StatelessWidget {
  const _SunTimesStrip({
    required this.isEnglish,
    required this.sunrise,
    required this.sunset,
  });

  final bool isEnglish;
  final String sunrise;
  final String sunset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SunChip(
            icon: Icons.wb_sunny_rounded,
            label: isEnglish ? 'Sunrise' : 'உதயம்',
            value: sunrise,
            color: const Color(0xFFF57C00),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SunChip(
            icon: Icons.nights_stay_rounded,
            label: isEnglish ? 'Sunset' : 'அஸ்தமனம்',
            value: sunset,
            color: const Color(0xFF3949AB),
          ),
        ),
      ],
    );
  }
}

class _SunChip extends StatelessWidget {
  const _SunChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoraSlotCard extends StatelessWidget {
  const _HoraSlotCard({
    required this.slot,
    required this.isEnglish,
    required this.timeFormat,
    this.isActive = false,
  });

  final HoraSlot slot;
  final bool isEnglish;
  final DateFormat timeFormat;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final lordLabel = AstrologyDisplayMapper.planet(
      slot.lord,
      isEnglish: isEnglish,
    );
    final range =
        '${timeFormat.format(slot.start)} – ${timeFormat.format(slot.end)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isActive
            ? AlpBrandColors.homeGold.withValues(alpha: 0.06)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? AlpBrandColors.homeGold.withValues(alpha: 0.35)
              : Colors.black.withValues(alpha: 0.06),
          width: isActive ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isActive)
            Container(
              width: 3,
              height: 44,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                gradient: AlpBrandColors.homeGoldGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          PlanetIconBadge.build(slot.lord, dimension: 38),
          const SizedBox(width: 12),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AlpBrandColors.homeGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${slot.number}',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AlpBrandColors.homeGold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lordLabel,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  range,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
                if (isActive) ...[
                  const SizedBox(height: 4),
                  Text(
                    isEnglish ? 'Now' : 'இப்போது',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.isEnglish,
    required this.message,
  });

  final bool isEnglish;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isEnglish
              ? 'Unable to calculate hora: $message'
              : 'ஹோரை கணக்கிட முடியவில்லை: $message',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AlpBrandColors.textSecondary),
        ),
      ),
    );
  }
}
