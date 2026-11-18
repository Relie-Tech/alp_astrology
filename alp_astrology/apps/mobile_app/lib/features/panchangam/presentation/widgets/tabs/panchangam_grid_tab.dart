import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../mappers/panchangam_display_mapper.dart';
import '../../models/panchangam_place.dart';
import '../../providers/panchangam_day_provider.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../../utils/panchangam_timing_utils.dart';
import '../panchangam_clock_builder.dart';
import '../panchangam_detail_card.dart';
import '../panchangam_hero_card.dart';
import '../panchangam_skeleton.dart';

/// Main Panchangam list for the selected day.
class PanchangamGridTab extends ConsumerWidget {
  const PanchangamGridTab({
    required this.selectedDate,
    required this.isEnglish,
    this.place,
    this.referenceMoment,
    this.useLiveClock = true,
    this.showNoteBanner = true,
    this.showHeroCard = true,
    super.key,
  });

  final DateTime selectedDate;
  final bool isEnglish;
  final PanchangamPlace? place;
  final DateTime? referenceMoment;
  final bool useLiveClock;
  final bool showNoteBanner;
  final bool showHeroCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<String>(
      valueListenable: sunriseMethodNotifier,
      builder: (context, sunriseMethod, _) {
        return ValueListenableBuilder<String>(
          valueListenable: horaFormulaNotifier,
          builder: (context, formula, __) {
            final timingsKey = panchangamTimingsKey(
              selectedDate: selectedDate,
              formula: formula,
              sunriseMethod: sunriseMethod,
              place: place,
              moment: referenceMoment,
            );
            final dayAsync = ref.watch(panchangamDayProvider(timingsKey));
            final resolvedPlace = place ?? PanchangamPlace.defaultPlace;
            final clockTick = referenceMoment ??
                DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                );

            return dayAsync.when(
              loading: () => const PanchangamGridSkeleton(),
              error: (error, _) => _ErrorState(
                isEnglish: isEnglish,
                message: error.toString(),
              ),
              data: (result) {
                final content = _PanchangamContent(
                  result: result,
                  selectedDate: selectedDate,
                  isEnglish: isEnglish,
                  clockTick: clockTick,
                  place: resolvedPlace,
                  showNoteBanner: showNoteBanner,
                  showHeroCard: showHeroCard,
                );

                if (useLiveClock) {
                  return PanchangamClockBuilder(
                    builder: (context, tick) => _PanchangamContent(
                      result: result,
                      selectedDate: selectedDate,
                      isEnglish: isEnglish,
                      clockTick: tick,
                      place: resolvedPlace,
                      showNoteBanner: showNoteBanner,
                      showHeroCard: showHeroCard,
                    ),
                  );
                }

                return content;
              },
            );
          },
        );
      },
    );
  }
}

class _PanchangamContent extends StatelessWidget {
  const _PanchangamContent({
    required this.result,
    required this.selectedDate,
    required this.isEnglish,
    required this.clockTick,
    required this.place,
    required this.showNoteBanner,
    required this.showHeroCard,
  });

  final PanchangamDayResult result;
  final DateTime selectedDate;
  final bool isEnglish;
  final DateTime clockTick;
  final PanchangamPlace place;
  final bool showNoteBanner;
  final bool showHeroCard;

  bool _isActive(PanchangamTimeRange range) {
    final timezoneOffset = EphemerisBirthInput.resolveTimezoneOffsetHours(
      place.timezone,
    );
    return PanchangamTimingUtils.isActiveSlot(
      selectedDate: selectedDate,
      start: range.start,
      end: range.end,
      timezoneOffsetHours: timezoneOffset,
      referenceNow: clockTick,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nakshatraEnglish = result.nakshatra.primary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        4,
        AlpFormLayout.pageH,
        AlpFormLayout.sectionGap,
      ),
      children: [
        if (showHeroCard) ...[
          PanchangamHeroCard(
            result: result,
            selectedDate: selectedDate,
            isEnglish: isEnglish,
            clockTick: clockTick,
            place: place,
          ),
          const SizedBox(height: 8),
        ],
        PanchangamDetailCard(
          title: isEnglish ? 'Panchanga Elements' : 'பஞ்சாங்க கூறுகள்',
          isEnglish: isEnglish,
          rows: [
            PanchangamDetailRow(
              label: isEnglish ? 'Tamil Year' : 'தமிழ் வருடம்',
              value: PanchangamDisplayMapper.tamilYear(
                result.tamilYear.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Tamil Month' : 'தமிழ் மாதம்',
              value: PanchangamDisplayMapper.tamilMonthWithDay(
                englishMonth: result.tamilMonth.primary,
                dayText: result.tamilMonth.secondary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Weekday' : 'கிழமை',
              value: PanchangamDisplayMapper.weekday(
                result.weekday.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
              value: AstrologyDisplayMapper.nakshatra(
                nakshatraEnglish,
                isEnglish: isEnglish,
              ),
              subtitle: PanchangamDisplayMapper.formatPanchangaPeriod(
                start: result.nakshatra.startAt,
                end: result.nakshatra.endAt,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Tithi' : 'திதி',
              value: PanchangamDisplayMapper.tithiLabel(
                result.tithi.primary,
                isEnglish: isEnglish,
              ),
              subtitle: result.tithi.secondary == null
                  ? null
                  : (isEnglish ? 'Ends ' : 'முடிவு ') +
                      result.tithi.secondary!,
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Yoga' : 'யோகம்',
              value: PanchangamDisplayMapper.yoga(result.yoga.primary, isEnglish: isEnglish),
              subtitle: result.yoga.secondary == null
                  ? null
                  : (isEnglish ? 'Ends ' : 'முடிவு ') + result.yoga.secondary!,
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Karana' : 'கரணம்',
              value: PanchangamDisplayMapper.karana(
                result.karana.primary,
                isEnglish: isEnglish,
              ),
              subtitle: result.karana.secondary == null
                  ? null
                  : (isEnglish ? 'Ends ' : 'முடிவு ') +
                      result.karana.secondary!,
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Pancha Pakshi' : 'பஞ்ச பட்சி',
              value: PanchangamDisplayMapper.bird(
                result.panchaPakshiBird.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Activity' : 'செயல்',
              value: PanchangamDisplayMapper.activity(
                result.panchaPakshiActivity.primary,
                isEnglish: isEnglish,
              ),
              subtitle: result.panchaPakshiActivity.endAt != null
                  ? (isEnglish
                      ? 'Ends ${PanchangamDisplayMapper.formatPanchangaInstant(result.panchaPakshiActivity.endAt!)}'
                      : 'முடிவு ${PanchangamDisplayMapper.formatPanchangaInstant(result.panchaPakshiActivity.endAt!)}')
                  : (result.panchaPakshiActivity.secondary == null
                      ? null
                      : (isEnglish ? 'Ends ' : 'முடிவு ') +
                          result.panchaPakshiActivity.secondary!),
            ),
            PanchangamDetailRow(
              label: isEnglish
                  ? 'Nakshatra Name Syllables'
                  : 'நட்சத்திர நாம எழுத்துக்கள்',
              value: isEnglish
                  ? result.nakshatraSyllables.primary
                  : PanchangamDisplayMapper.nakshatraSyllables(
                      nakshatraEnglish,
                      isEnglish: false,
                    ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PanchangamDetailCard(
          title: isEnglish ? 'Inauspicious Timings' : 'அசுப நேரங்கள்',
          isEnglish: isEnglish,
          variant: PanchangamCardVariant.inauspicious,
          rows: [
            PanchangamDetailRow(
              label: isEnglish ? 'Rahu Kaalam' : 'ராகு காலம்',
              value: PanchangamDisplayMapper.formatTimeRange(result.rahuKalam),
              isActive: _isActive(result.rahuKalam),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Yamagandam' : 'எமகண்டம்',
              value: PanchangamDisplayMapper.formatTimeRange(result.yamagandam),
              isActive: _isActive(result.yamagandam),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Gulikai Kaalam' : 'குளிகை காலம்',
              value: PanchangamDisplayMapper.formatTimeRange(result.gulikai),
              isActive: _isActive(result.gulikai),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PanchangamDetailCard(
          title: isEnglish ? 'Auspicious Timings' : 'நல்ல நேரங்கள்',
          isEnglish: isEnglish,
          variant: PanchangamCardVariant.auspicious,
          rows: [
            PanchangamDetailRow(
              label: isEnglish ? 'Brahma Muhurta' : 'பிரம்ம முகூர்த்தம்',
              value: PanchangamDisplayMapper.formatTimeRange(result.brahmaMuhurta),
              isActive: _isActive(result.brahmaMuhurta),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PanchangamDetailCard(
          title: isEnglish ? 'Lords & Calendar' : 'அதிபதிகள் & நாள்காட்டி',
          isEnglish: isEnglish,
          rows: [
            PanchangamDetailRow(
              label: isEnglish ? 'Nakshatra Lord' : 'நட்சத்திர அதிபதி',
              value: PanchangamDisplayMapper.planetLord(
                result.nakshatraLord.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Tithi Lord' : 'திதி அதிபதி',
              value: PanchangamDisplayMapper.planetLord(
                result.tithiLord.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Lunar Month' : 'சந்திர மாதம்',
              value: PanchangamDisplayMapper.tamilMonth(
                result.lunarMonth.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Solar Month' : 'சூரிய மாதம்',
              value: PanchangamDisplayMapper.solarMonth(
                result.solarMonth.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Ritu' : 'ருது',
              value: PanchangamDisplayMapper.ritu(result.ritu.primary, isEnglish: isEnglish),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Hora Lord' : 'ஓரை அதிபதி',
              value: PanchangamDisplayMapper.planetLord(
                result.horaLord.primary,
                isEnglish: isEnglish,
              ),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Sunrise' : 'சூரிய உதயம்',
              value: PanchangamDisplayMapper.formatSunTime(result.sunrise),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Sunset' : 'சூரிய அஸ்தமனம்',
              value: PanchangamDisplayMapper.formatSunTime(result.sunset),
            ),
            PanchangamDetailRow(
              label: isEnglish ? 'Ayanamsa' : 'அயனாம்சம்',
              value: PanchangamDisplayMapper.formatAyanamsa(result.ayanamsaDegrees),
            ),
          ],
        ),
        if (showNoteBanner) ...[
          const SizedBox(height: 12),
          PanchangamNoteBanner(
            text: isEnglish
                ? 'Note: "+" indicates very benefic, "-" indicates very malefic, '
                    'others mildly benefic or malefic.'
                : 'குறிப்பு: "+" மிகவும் நல்லது, "-" மிகவும் கெட்டது, '
                    'மற்றவை நன்மை/தீமை குறைவாக.',
          ),
        ],
      ],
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AlpBrandColors.homeGold,
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish
                  ? 'Could not load Panchangam'
                  : 'பஞ்சாங்கம் ஏற்ற முடியவில்லை',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
