import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/nakshatra_lord.dart';
import '../../engine/utils/rasi_sign_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../mappers/astrology_display_mapper.dart';
import '../mappers/rule5_chart_data_mapper.dart';
import '../mappers/tithi_soonya_rasi.dart';

/// Single-glance Unified ALP Verdict Summary Card for professional astrologers.
/// Displays ALP Rasi Lord, Star Lord, Tithi Soonya and 6/8/10/12 occupants at a glance.
class HoroscopeVerdictCard extends StatefulWidget {
  const HoroscopeVerdictCard({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.initiallyExpanded = true,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool initiallyExpanded;

  @override
  State<HoroscopeVerdictCard> createState() => _HoroscopeVerdictCardState();
}

class _HoroscopeVerdictCardState extends State<HoroscopeVerdictCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final birthLagnaLongitude = result.lagnamResult.longitude;
    if (birthLagnaLongitude == null) {
      return const SizedBox.shrink();
    }

    final isEn = widget.isEnglish;
    final alpLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: widget.birthDetails.dateTimeOfBirth,
      moment: widget.eventMoment,
    );

    final alpSignName = ZodiacSign.nameForLongitude(alpLongitude);
    final alpSignDisplay = AstrologyDisplayMapper.sign(alpSignName, isEnglish: isEn);
    final nakshatraInfo = NakshatraResolver.resolve(alpLongitude);
    final starNameDisplay = AstrologyDisplayMapper.nakshatra(nakshatraInfo.name, isEnglish: isEn);

    // Rule 1: Rasi Lord
    final rasiLord = RasiSignLord.planetForSign(alpSignName) ?? '-';
    final rasiLordDisplay = AstrologyDisplayMapper.planet(rasiLord, isEnglish: isEn);

    // Rule 2: Star Lord
    final starLord = NakshatraLord.planetAtLongitude(alpLongitude);
    final starLordDisplay = AstrologyDisplayMapper.planet(starLord, isEnglish: isEn);

    // Rule 4: Tithi Soonya
    final sunPos = result.planetResult.positions.firstWhere((p) => p.planetName == 'Sun');
    final moonPos = result.planetResult.positions.firstWhere((p) => p.planetName == 'Moon');
    final soonyaResolve = TithiSoonyaRasi.resolve(
      sunPos.longitude ?? 0.0,
      moonPos.longitude ?? 0.0,
    );
    final soonyaDisplays = soonyaResolve.soonyaSigns
        .map((s) => AstrologyDisplayMapper.sign(s, isEnglish: isEn))
        .join(', ');

    // Rule 5: 6, 8, 10, 12 Bhavas
    final rule5 = Rule5ChartDataMapper.fromHoroscopeResult(
      result: result,
      birthDetails: widget.birthDetails,
      eventMoment: widget.eventMoment,
      isEnglish: isEn,
    );

    final active681012 = rule5?.summaries
            .map((s) => s.displayLine(isEnglish: isEn))
            .join(' | ') ??
        '';


    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD97706).withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Bar
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFFFBEB), // Soft Gold Tint
                    Color(0xFFFEF3C7),
                  ],
                ),
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(15))
                    : BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD97706),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.insights,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEn ? 'ALP Master Verdict Matrix' : 'ALP ஒற்றைப் பார்வை தீர்ப்பு அட்டை',
                      style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFFB45309),
                  ),
                ],
              ),
            ),
          ),

          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                children: [
                  // Row 1: Lords Matrix
                  Row(
                    children: [
                      _buildPill(
                        label: isEn ? 'Rasi Lord (R1)' : 'ராசி நாதன் (விதி 1)',
                        value: rasiLordDisplay,
                        color: const Color(0xFFD97706),
                        isEnglish: isEn,
                      ),
                      const SizedBox(width: 10),
                      _buildPill(
                        label: isEn ? 'Star Lord (R2)' : 'நட்சத்திர நாதன் (விதி 2)',
                        value: starLordDisplay,
                        color: const Color(0xFF2563EB),
                        isEnglish: isEn,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Row 2: ALP Point Details
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEn
                              ? 'ALP: $alpSignDisplay · $starNameDisplay (${nakshatraInfo.pada})'
                              : 'ALP: $alpSignDisplay · $starNameDisplay (${nakshatraInfo.pada}ம் பாதம்)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AlpBrandColors.textPrimary,
                          ),
                        ),
                        Text(
                          isEn ? 'Rules 1–3 Active' : 'விதிகள் 1–3 இணைவு',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Row 3: Tithi Soonya
                  if (soonyaDisplays.isNotEmpty)
                    _buildDataRow(
                      icon: Icons.warning_amber_rounded,
                      iconColor: const Color(0xFFDC2626),
                      label: isEn ? 'Tithi Soonya (R4):' : 'திதி சூன்ய ராசிகள் (விதி 4):',
                      value: soonyaDisplays,
                      isEnglish: isEn,
                    ),

                  // Row 4: 6, 8, 10, 12 Bhavas
                  if (active681012.isNotEmpty)
                    _buildDataRow(
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xFF0D9488),
                      label: isEn ? 'ALP 6,8,10,12 Grahas (R5):' : '6, 8, 10, 12 பாவ கிரகங்கள் (விதி 5):',
                      value: active681012,
                      isEnglish: isEn,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPill({
    required String label,
    required String value,
    required Color color,
    required bool isEnglish,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required bool isEnglish,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
