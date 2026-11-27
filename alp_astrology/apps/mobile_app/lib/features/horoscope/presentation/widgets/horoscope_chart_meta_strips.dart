import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../mappers/chart_meta_footer_mapper.dart';
import '../providers/horoscope_hora_provider.dart';

/// Hora / Dasha panel between rasi chart and graha table.
class HoroscopeChartMetaStrips extends ConsumerWidget {
  const HoroscopeChartMetaStrips({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.onDashaTap,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final VoidCallback? onDashaTap;

  static const LinearGradient _dashaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[
      Color(0xFFE36200),
      Color(0xFFFDC64F),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bodyFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    final horaQuery = HoroscopeHoraQuery(
      birthDetails: birthDetails,
      eventMoment: birthDetails.dateTimeOfBirth,
      horaFormula: horaFormulaNotifier.value,
      sunriseMethod: sunriseMethodNotifier.value,
    );
    final horaAsync = ref.watch(horoscopeHoraLordProvider(horaQuery));

    final isPaid = isPaidVersionNotifier.value;
    final horaDasha = horaAsync.when(
      data: (horaLord) => ChartMetaFooterMapper.horaDashaValues(
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        horaLord: horaLord,
        isPaid: isPaid,
      ),
      loading: () => ChartMetaFooterMapper.horaDashaValues(
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        isPaid: isPaid,
      ),
      error: (_, __) => ChartMetaFooterMapper.horaDashaValues(
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        isPaid: isPaid,
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: Colors.black.withValues(alpha: 0.18), width: 2),
          right: BorderSide(color: Colors.black.withValues(alpha: 0.18), width: 2),
          bottom: BorderSide(color: Colors.black.withValues(alpha: 0.18), width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MetaSection(
            label: isEnglish ? 'Hora' : 'ஹோரா',
            value: horaDasha.hora,
            bodyFont: bodyFont,
            tint: AlpBrandColors.homeGoldLight.withValues(alpha: 0.18),
            accent: AlpBrandColors.homeGold,
            compact: true,
          ),
          _TappableMetaSection(
            label: isEnglish ? 'Dasha' : 'தசா',
            value: horaDasha.dasha,
            bodyFont: bodyFont,
            gradient: _dashaGradient,
            onTap: onDashaTap,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _TappableMetaSection extends StatelessWidget {
  const _TappableMetaSection({
    required this.label,
    required this.value,
    required this.bodyFont,
    required this.gradient,
    this.onTap,
    this.isLast = false,
  });

  final String label;
  final String value;
  final TextStyle bodyFont;
  final Gradient gradient;
  final VoidCallback? onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            border: Border(
              bottom: isLast
                  ? BorderSide.none
                  : BorderSide(
                      color: Colors.black.withValues(alpha: 0.12),
                    ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.45,
                        color: Colors.white,
                        height: 1.2,
                        shadows: const [
                          Shadow(
                            color: Color(0x33000000),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    if (onTap != null) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.touch_app_outlined,
                        size: 15,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: bodyFont.copyWith(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.35,
                    shadows: const [
                      Shadow(
                        color: Color(0x40000000),
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaSection extends StatelessWidget {
  const _MetaSection({
    required this.label,
    required this.value,
    required this.bodyFont,
    required this.tint,
    required this.accent,
    this.compact = false,
  });

  final String label;
  final String value;
  final TextStyle bodyFont;
  final Color tint;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint,
        border: Border(
          bottom: BorderSide(
            color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
          ),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 3,
              color: accent.withValues(alpha: 0.75),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  compact ? 10 : 12,
                  14,
                  10,
                ),
                child: Column(
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.35,
                        color: accent,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: compact ? 4 : 6),
                    Text(
                      value,
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AlpBrandColors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
