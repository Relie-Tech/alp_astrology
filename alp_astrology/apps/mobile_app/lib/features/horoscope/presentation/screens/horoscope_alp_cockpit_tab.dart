import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/utils/nakshatra_lord.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../mappers/astrology_display_mapper.dart';
import '../mappers/rule5_chart_data_mapper.dart';
import '../mappers/rule_chart_support.dart';
import '../mappers/tithi_soonya_rasi.dart';
import '../models/rule5_chart_output.dart';
import '../providers/horoscope_ab_provider.dart';
import '../providers/horoscope_arp_provider.dart';

/// The Premier "ALP Master Cockpit" — synthesizes Rules 1 to 5, AB, and ARP
/// into a unified, high-density telemetry command center for professional astrologers.
class HoroscopeAlpCockpitTab extends ConsumerWidget {
  const HoroscopeAlpCockpitTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;

  static final DateFormat _dtFormat = DateFormat('dd-MMM-yyyy HH:mm');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final birthLagnaLongitude = result.lagnamResult.longitude;
        if (birthLagnaLongitude == null) {
          return Center(
            child: Text(
              isEnglish ? 'Lagna data is not available.' : 'லக்னத் தரவு கிடைக்கவில்லை.',
              style: AlpTypography.forLanguage(isEnglish: isEnglish),
            ),
          );
        }

        // 1. Calculate ALP Longitude at the current event moment.
        final alpLongitude = AlpProgressionService.alpLongitudeAt(
          birthLagnaLongitude: birthLagnaLongitude,
          birthDateTime: birthDetails.dateTimeOfBirth,
          moment: eventMoment,
        );

        final alpSignName = ZodiacSign.nameForLongitude(alpLongitude);
        final alpDegreeInSign = ZodiacSign.degreeInSign(alpLongitude);
        final nakshatraInfo = NakshatraResolver.resolve(alpLongitude);

        // 2. Rule 1: ALP Rasi Lord at birth.
        final rasiLordName = RasiSignLord.planetForSign(alpSignName);
        final rasiLordPos = rasiLordName == null
            ? null
            : RuleChartSupport.birthPosition(result.planetResult, rasiLordName);

        // 3. Rule 2: ALP Star Lord at birth.
        final starLordName = NakshatraLord.planetAtLongitude(alpLongitude);
        final starLordPos = RuleChartSupport.birthPosition(result.planetResult, starLordName);

        // 4. Rule 4: Tithi Soonya Rasis & 6, 8, 10, 12 Lords.
        final sunPos = result.planetResult.positions.firstWhere((p) => p.planetName == 'Sun');
        final moonPos = result.planetResult.positions.firstWhere((p) => p.planetName == 'Moon');
        final soonyaResolve = TithiSoonyaRasi.resolve(
          sunPos.longitude ?? 0.0,
          moonPos.longitude ?? 0.0,
        );
        final soonyaSignNames = soonyaResolve.soonyaSigns;

        // 5. Rule 5: Planets in ALP Bhavas 6, 8, 10, 12 and their lordships.
        final rule5Output = Rule5ChartDataMapper.fromHoroscopeResult(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        );

        // 6. AB (Akshaya Bhukti) 33.75-day active slot.
        final abQuery = HoroscopeAbQuery(
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          birthLagnaLongitude: birthLagnaLongitude,
        );
        final abResult = ref.watch(horoscopeAbProvider(abQuery));

        // 7. ARP (Akshaya Rasi Paddathi)
        final arpQuery = HoroscopeArpQuery(
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          birthMoonLongitude: moonPos.longitude ?? 0.0,
        );
        final arpResult = ref.watch(horoscopeArpProvider(arpQuery));

        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: AlpResponsive.pageHorizontalPadding(context),
            vertical: 12,
          ),
          children: [
            // 🌟 1. Master HUD: Current ALP Telemetry
            _buildAlpHudCard(
              context: context,
              isEnglish: isEnglish,
              alpSignName: alpSignName,
              alpLongitude: alpLongitude,
              alpDegreeInSign: alpDegreeInSign,
              nakshatraName: nakshatraInfo.name,
              pada: nakshatraInfo.pada,
            ),
            const SizedBox(height: 14),

            // 👑 2. Rules 1, 2, 3: The Command Triad
            Text(
              isEnglish ? 'ALP Ruling Hierarchy (Rules 1 – 3)' : 'ALP ஆளும் முப்பெரும் அதிபதிகள் (விதிகள் 1–3)',
              style: AlpTypography.forLanguage(
                isEnglish: isEnglish,
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildRuleCard(
              context: context,
              ruleNumber: 1,
              titleEn: 'ALP Sign Lord (Rasi Adhipathi)',
              titleTa: 'விதி 1: ALP ராசி அதிபதி',
              planetName: rasiLordName ?? 'Unknown',
              birthSign: rasiLordPos?.signName,
              birthDegree: rasiLordPos?.degree,
              isRetrograde: rasiLordPos?.isRetrograde ?? false,
              isEnglish: isEnglish,
              accentColor: const Color(0xFF1565C0), // Deep Royal Blue
            ),
            const SizedBox(height: 8),
            _buildRuleCard(
              context: context,
              ruleNumber: 2,
              titleEn: 'ALP Star Lord (Nakshatra Pulli)',
              titleTa: 'விதி 2: ALP நட்சத்திர புள்ளி அதிபதி',
              planetName: starLordName,
              birthSign: starLordPos?.signName,
              birthDegree: starLordPos?.degree,
              isRetrograde: starLordPos?.isRetrograde ?? false,
              isEnglish: isEnglish,
              accentColor: const Color(0xFF2E7D32), // Deep Forest Green
            ),
            const SizedBox(height: 14),

            // ⚠️ 3. Rule 4: Tithi Soonya & Obstruction Matrix
            _buildRule4Card(
              context: context,
              isEnglish: isEnglish,
              tithiIndex: soonyaResolve.tithiIndex,
              soonyaSignNames: soonyaSignNames,
              allPlanets: result.planetResult.positions,
            ),
            const SizedBox(height: 14),

            // ⚡ 4. Rule 5: Planets in ALP 6, 8, 10, 12 Bhavas
            _buildRule5Card(
              context: context,
              isEnglish: isEnglish,
              summaries: rule5Output?.summaries ?? const [],
            ),
            const SizedBox(height: 14),

            // ⏳ 5. Chronometry: AB (33.75 Days) & ARP
            _buildChronometryCard(
              context: context,
              isEnglish: isEnglish,
              abResult: abResult,
              arpResult: arpResult,
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  /// Master HUD Header displaying the active progression coordinates.
  Widget _buildAlpHudCard({
    required BuildContext context,
    required bool isEnglish,
    required String alpSignName,
    required double alpLongitude,
    required double alpDegreeInSign,
    required String nakshatraName,
    required int pada,
  }) {
    final signLabel = AstrologyDisplayMapper.sign(alpSignName, isEnglish: isEnglish);
    final starLabel = AstrologyDisplayMapper.nakshatra(nakshatraName, isEnglish: isEnglish);
    final dms = _formatDms(alpDegreeInSign);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AlpBrandColors.primary,
            AlpBrandColors.primary.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AlpBrandColors.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ALP PROGRESSION HUD',
                  style: AlpTypography.tabular(
                    isEnglish: true,
                    textStyle: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.radar_rounded, color: Colors.white70, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                signLabel,
                style: AlpTypography.forLanguage(
                  isEnglish: isEnglish,
                  textStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                dms,
                style: AlpTypography.tabular(
                  isEnglish: true,
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFD54F), // Amber Gold
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 16),
                const SizedBox(width: 6),
                Text(
                  '$starLabel — $pada ${isEnglish ? 'Pada' : 'ஆம் பாதம்'}',
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _dtFormat.format(eventMoment),
                  style: AlpTypography.tabular(
                    isEnglish: true,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Individual Rule Card for Rules 1 & 2.
  Widget _buildRuleCard({
    required BuildContext context,
    required int ruleNumber,
    required String titleEn,
    required String titleTa,
    required String planetName,
    required String? birthSign,
    required double? birthDegree,
    required bool isRetrograde,
    required bool isEnglish,
    required Color accentColor,
  }) {
    final planetLabel = AstrologyDisplayMapper.planet(planetName, isEnglish: isEnglish);
    final signLabel = birthSign == null
        ? '-'
        : AstrologyDisplayMapper.sign(birthSign, isEnglish: isEnglish);
    final dms = birthDegree == null ? '' : _formatDms(birthDegree);
    final retroBadge = isRetrograde ? ' (வக்ரம் / Retro)' : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'R$ruleNumber',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: accentColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish ? titleEn : titleTa,
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AlpBrandColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                RichText(
                  text: TextSpan(
                    style: AlpTypography.forLanguage(
                      isEnglish: isEnglish,
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AlpBrandColors.textPrimary,
                      ),
                    ),
                    children: [
                      TextSpan(
                        text: planetLabel,
                        style: TextStyle(color: accentColor),
                      ),
                      TextSpan(
                        text: ' ➔ $signLabel $dms$retroBadge',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Rule 4 Card: Tithi Soonya Rasis & Affected Natal Planets.
  Widget _buildRule4Card({
    required BuildContext context,
    required bool isEnglish,
    required int tithiIndex,
    required List<String> soonyaSignNames,
    required List<PlanetPosition> allPlanets,
  }) {
    final tithiName = (tithiIndex >= 0 && tithiIndex < TithiSoonyaRasi.tithiNames.length)
        ? TithiSoonyaRasi.tithiNames[tithiIndex]
        : '-';

    final stuckPlanets = allPlanets
        .where((p) => soonyaSignNames.contains(p.signName))
        .map((p) => AstrologyDisplayMapper.planet(p.planetName, isEnglish: isEnglish))
        .toList();

    final soonyaRasiLabels = soonyaSignNames
        .map((s) => AstrologyDisplayMapper.sign(s, isEnglish: isEnglish))
        .join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEF9A9A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.block_flipped, color: Colors.red, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'Rule 4: Tithi Soonya Obstruction'
                      : 'விதி 4: திதி சூன்ய தடை ராசிகள்',
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.red.shade900,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tithiName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isEnglish
                ? 'Void / Soonya Signs: ${soonyaRasiLabels.isEmpty ? 'None' : soonyaRasiLabels}'
                : 'சூன்ய ராசிகள்: ${soonyaRasiLabels.isEmpty ? 'எதுவுமில்லை' : soonyaRasiLabels}',
            style: AlpTypography.forLanguage(
              isEnglish: isEnglish,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ),
          if (stuckPlanets.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              isEnglish
                  ? '⚠️ Planets blocked in Soonya: ${stuckPlanets.join(', ')}'
                  : '⚠️ சூன்யத்தில் சிக்கிய கிரகங்கள்: ${stuckPlanets.join(', ')}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.red.shade800,
              ),
            ),
          ] else ...[
            const SizedBox(height: 4),
            Text(
              isEnglish
                  ? '✅ No natal planets trapped in Soonya signs.'
                  : '✅ சூன்ய ராசியில் எந்த கிரகமும் சிக்கவில்லை.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.green.shade800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Rule 5 Card: Planets in Bhavas 6, 8, 10, 12 from ALP.
  Widget _buildRule5Card({
    required BuildContext context,
    required bool isEnglish,
    required List<Rule5BhavaPlanetSummary> summaries,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.flash_on_rounded, color: Colors.deepPurple.shade700, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEnglish
                      ? 'Rule 5: Planets in ALP 6, 8, 10, 12 Bhavas'
                      : 'விதி 5: ALP 6, 8, 10, 12-ல் உள்ள கிரகங்கள் & ஆதிபத்தியம்',
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.deepPurple.shade900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (summaries.isEmpty)
            Text(
              isEnglish
                  ? 'No planets situated in ALP 6, 8, 10, or 12th houses.'
                  : 'ALP லக்னத்திற்கு 6, 8, 10, 12-ல் எந்த கிரகங்களும் இல்லை.',
              style: AlpTypography.forLanguage(
                isEnglish: isEnglish,
                textStyle: const TextStyle(fontSize: 12.5, color: AlpBrandColors.textSecondary),
              ),
            )
          else
            for (final summary in summaries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ', style: TextStyle(color: Colors.deepPurple.shade700, fontWeight: FontWeight.w900)),
                    Expanded(
                      child: Text(
                        summary.displayLine(isEnglish: isEnglish),
                        style: AlpTypography.forLanguage(
                          isEnglish: isEnglish,
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AlpBrandColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  /// Chronometry Card: Active AB (33.75 Days) Slot & ARP Mapping.
  Widget _buildChronometryCard({
    required BuildContext context,
    required bool isEnglish,
    required AlpAbResult abResult,
    required AlpArpResult arpResult,
  }) {
    final abSignName = ZodiacSign.names[abResult.activeRashiIndex];
    final abSign = AstrologyDisplayMapper.sign(abSignName, isEnglish: isEnglish);
    final abStart = _dtFormat.format(abResult.slotStartTime.toLocal());
    final abEnd = _dtFormat.format(abResult.slotEndTime.toLocal());
    final arpSignName = ZodiacSign.nameForLongitude(arpResult.arpLongitude);
    final arpSign = AstrologyDisplayMapper.sign(arpSignName, isEnglish: isEnglish);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4), // Warm Mint Green
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.timelapse_rounded, color: Colors.green, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEnglish ? 'Chronometry: AB (33.75 Days) & ARP' : 'காலக்கணிதம்: AB (33.75 நாட்கள்) & ARP',
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.green.shade900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEnglish ? 'Active AB Rasi' : 'நடப்பு AB ராசி',
                        style: TextStyle(fontSize: 11, color: Colors.green.shade800, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        abSign,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$abStart ➔ $abEnd',
                        style: AlpTypography.tabular(
                          isEnglish: true,
                          textStyle: TextStyle(fontSize: 10, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEnglish ? 'Active ARP Rasi' : 'நடப்பு ARP ராசி',
                        style: TextStyle(fontSize: 11, color: Colors.green.shade800, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        arpSign,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEnglish ? 'Dasha-Rasi Anchor' : 'தசா-ராசி தொடர்பு',
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDms(double degrees) {
    var deg = degrees.floor();
    var minFloat = (degrees - deg) * 60;
    var min = minFloat.floor();
    var sec = ((minFloat - min) * 60).round();
    if (sec >= 60) {
      sec -= 60;
      min += 1;
    }
    if (min >= 60) {
      min -= 60;
      deg += 1;
    }
    return '$deg° ${min.toString().padLeft(2, '0')}′ ${sec.toString().padLeft(2, '0')}″';
  }
}
