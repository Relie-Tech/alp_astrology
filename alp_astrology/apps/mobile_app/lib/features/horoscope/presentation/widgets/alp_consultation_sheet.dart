import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:alp_engine/alp_engine.dart';

import '../../../client_management/domain/entities/client.dart';
import '../../../../theme/app_theme.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/models/planet_position_calculation_result.dart';
import '../../engine/utils/nakshatra_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../mappers/astrology_display_mapper.dart';
import '../mappers/chart_data_mapper.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';

/// Ultra-high definition consultation sheet widget designed to render perfectly on A4.
///
/// Because it is rendered via Flutter's Skia/Impeller engine, HarfBuzz complex text
/// shaping is used natively — guaranteeing that all Tamil ligatures, vowel signs,
/// and combining marks render with 100% typographic perfection with zero broken characters.
class AlpConsultationSheet extends StatelessWidget {
  const AlpConsultationSheet({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.showRasiPlanetDegrees = true,
    this.showAlpDurationRanges = true,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool showRasiPlanetDegrees;
  final bool showAlpDurationRanges;

  static const Color _cPurple = Color(0xFF2E1045);
  static const Color _cGold = Color(0xFFD97706);
  static const Color _cGoldBorder = Color(0xFFF59E0B);
  static const Color _cGoldLight = Color(0xFFFFFBEB);
  static const Color _cGoldText = Color(0xFFB45309);
  static const Color _cDarkText = Color(0xFF1E293B);
  static const Color _cMutedText = Color(0xFF64748B);
  static const Color _cBorder = Color(0xFFCBD5E1);
  static const Color _cSoonya = Color(0xFFF1F5F9);
  static const Color _cViolet = Color(0xFF7C3AED);

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');

  static String _formatDate(DateTime dt) => _dateFormat.format(dt);
  static String _formatTime(DateTime dt) => _timeFormat.format(dt);

  static String _formatDms(double deg) {
    final d = deg.floor();
    final m = ((deg - d) * 60).floor();
    final s = ((((deg - d) * 60) - m) * 60).round();
    return "$d°${m.toString().padLeft(2, '0')}'${s.toString().padLeft(2, '0')}\"";
  }

  static String _tamilPlanetName(String english) {
    switch (english.toLowerCase()) {
      case 'sun':
        return 'சூரியன்';
      case 'moon':
        return 'சந்திரன்';
      case 'mars':
        return 'செவ்வாய்';
      case 'mercury':
        return 'புதன்';
      case 'jupiter':
        return 'குரு';
      case 'venus':
        return 'சுக்கிரன்';
      case 'saturn':
        return 'சனி';
      case 'rahu':
        return 'ராகு';
      case 'ketu':
        return 'கேது';
      case 'lagna':
        return 'லக்னம்';
      default:
        return english;
    }
  }

  static String _tamilCompactPlanet(String english) {
    switch (english.toLowerCase()) {
      case 'sun':
        return 'சூ';
      case 'moon':
        return 'சந்';
      case 'mars':
        return 'செவ்';
      case 'mercury':
        return 'புத';
      case 'jupiter':
        return 'குரு';
      case 'venus':
        return 'சுக்';
      case 'saturn':
        return 'சனி';
      case 'rahu':
        return 'ரா';
      case 'ketu':
        return 'கே';
      case 'lagna':
        return 'லக்';
      case 'alp':
        return 'ALP';
      default:
        return english;
    }
  }

  static String _tamilDashaLabel(String english) {
    final parts = english.split('/');
    final mapped = parts.map((p) => _tamilPlanetName(p.trim())).toList();
    return mapped.join('/');
  }

  static String _tamilDashaBalance(String english) {
    var str = english;
    str = str.replaceAll('years', 'வருடங்கள்').replaceAll('year', 'வருடம்');
    str = str.replaceAll('months', 'மாதங்கள்').replaceAll('month', 'மாதம்');
    str = str.replaceAll('days', 'நாட்கள்').replaceAll('day', 'நாள்');
    return str;
  }

  @override
  Widget build(BuildContext context) {
    final birthLagnaLong = result.lagnamResult.longitude ?? 0.0;
    final alpLong = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLong,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
    final alpSignName = ZodiacSign.nameForLongitude(alpLong);
    final alpDeg = ZodiacSign.degreeInSign(alpLong);
    final alpNak = NakshatraResolver.resolve(alpLong);

    final ageTotalDays =
        eventMoment.difference(birthDetails.dateTimeOfBirth).inDays;
    final ageYears = ageTotalDays ~/ 365;
    final ageMonths = (ageTotalDays % 365) ~/ 30;
    final ageDays = (ageTotalDays % 365) % 30;

    final chartData = ChartDataMapper.fromHoroscopeResult(
      result,
      type: ChartType.rasi,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    return Theme(
      data: AppTheme.light(isEnglish: isEnglish),
      child: Container(
        width: 794,
        height: 1123,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Stack(
          children: [
            // Center Watermark: Official ALP Logo
            Positioned.fill(
              child: Center(
                child: Opacity(
                  opacity: 0.065,
                  child: Image.asset(
                    'assets/images/alp_logo.png',
                    width: 330,
                    height: 330,
                    errorBuilder: (_, __, ___) => const Text(
                      'ALP ASTROLOGY',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: _cPurple,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Main Document Content
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header Banner
                _buildHeaderBanner(),
                const SizedBox(height: 8),

                // 2. Client & Metadata Bar
                _buildMetadataBar(
                  alpSignName: alpSignName,
                  alpDeg: alpDeg,
                  alpNakName: alpNak.name,
                  alpNakPada: alpNak.pada,
                ),
                const SizedBox(height: 10),

                // 3. South Indian Chart (4x4 Grid)
                _buildSouthIndianChart(
                  chartData: chartData,
                  alpSignName: alpSignName,
                  alpDeg: alpDeg,
                  alpNakName: alpNak.name,
                  alpNakPada: alpNak.pada,
                  ageYears: ageYears,
                  ageMonths: ageMonths,
                  ageDays: ageDays,
                ),
                const SizedBox(height: 10),

                // 4. Planetary Coordinates Table
                _buildPlanetaryDetailsTable(),
                const SizedBox(height: 8),

                // 5. Consultation & Running Dasha Summary
                _buildConsultationSummary(
                  alpSignName: alpSignName,
                  alpDeg: alpDeg,
                  alpNakName: alpNak.name,
                  alpNakPada: alpNak.pada,
                ),
                const Spacer(),

                // 6. Footer
                _buildFooter(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _cPurple,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Image.asset(
                  'assets/images/alp_logo.png',
                  width: 36,
                  height: 36,
                  errorBuilder: (_, __, ___) => const SizedBox(width: 36),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          isEnglish ? 'ALP ASTROLOGY' : 'அட்சய லக்ன பத்ததி (ALP)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          isEnglish
                              ? 'Akshaya Lagna Paddhati • Scientific Precision Astrological System'
                              : 'அட்சய லக்ன பத்ததி • அதிநவீன அறிவியல் ஜோதிட முறை',
                          style: const TextStyle(
                            fontSize: 8,
                            color: Color(0xFFE9D5FF),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          isEnglish
                              ? 'Founder: Dr. S. Pothuvudaimoorthy • Certified Consultation Horoscope'
                              : 'நிறுவனர்: முனைவர் S. பொதுவுடைமூர்த்தி • அங்கீகரிக்கப்பட்ட ஜாதக அறிக்கை',
                          style: const TextStyle(
                            fontSize: 7.2,
                            color: Color(0xFFFDE68A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: _cGold,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  isEnglish ? 'OFFICIAL CHART' : 'அங்கீகரிக்கப்பட்ட ஜாதகம்',
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${isEnglish ? "Date" : "நாள்"}: ${_formatDate(eventMoment)}',
                style: const TextStyle(
                  fontSize: 7.5,
                  color: Color(0xFFF3E8FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataBar({
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
  }) {
    final genderText = isEnglish
        ? birthDetails.gender.name.toUpperCase()
        : (birthDetails.gender == ClientGender.female ? 'பெண்' : 'ஆண்');

    final janmaLagnaText = isEnglish
        ? '${result.lagnam} (${result.ascendantDegree?.toStringAsFixed(1) ?? '—'}°)'
        : '${AstrologyDisplayMapper.sign(result.lagnam, isEnglish: false)} (${result.ascendantDegree?.toStringAsFixed(1) ?? '—'}°)';

    final janmaStarText = isEnglish
        ? result.nakshatraLabel
        : AstrologyDisplayMapper.nakshatraWithPada(
            englishName: result.nakshatraResult.name,
            pada: result.nakshatraResult.pada,
            isEnglish: false,
          );

    final currentAlpSign = isEnglish
        ? alpSignName
        : AstrologyDisplayMapper.sign(alpSignName, isEnglish: false);
    final currentAlpStar = isEnglish
        ? alpNakName
        : AstrologyDisplayMapper.nakshatra(alpNakName, isEnglish: false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _cGoldLight,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: _cGoldBorder, width: 0.8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Text(
                        isEnglish ? 'Name: ' : 'பெயர்: ',
                        style: const TextStyle(fontSize: 8.5, color: _cMutedText),
                      ),
                      Text(
                        birthDetails.name,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: _cPurple,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($genderText)',
                        style: const TextStyle(fontSize: 8, color: _cMutedText),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Text(
                        isEnglish ? 'Birth: ' : 'பிறப்பு: ',
                        style: const TextStyle(fontSize: 8, color: _cMutedText),
                      ),
                      Text(
                        '${_formatDate(birthDetails.dateTimeOfBirth)} ${_formatTime(birthDetails.dateTimeOfBirth)}',
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: _cDarkText,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '• ${isEnglish ? "Place" : "பிறந்த ஊர்"}: ${birthDetails.city}, ${birthDetails.state}',
                        style: const TextStyle(fontSize: 8, color: _cDarkText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    children: [
                      Text(
                        isEnglish ? 'Janma Lagna: ' : 'ஜென்ம லக்னம்: ',
                        style: const TextStyle(fontSize: 8, color: _cMutedText),
                      ),
                      Text(
                        janmaLagnaText,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: _cGoldText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isEnglish ? 'Janma Star: ' : 'ஜென்ம நட்சத்திரம்: ',
                        style: const TextStyle(fontSize: 8, color: _cMutedText),
                      ),
                      Text(
                        janmaStarText,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: _cDarkText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    children: [
                      Text(
                        isEnglish
                            ? 'Current ALP Lagna: '
                            : 'நடப்பு ALP லக்னம்: ',
                        style: const TextStyle(fontSize: 8, color: _cMutedText),
                      ),
                      Text(
                        '$currentAlpSign (${alpDeg.toStringAsFixed(1)}°) • $currentAlpStar ${isEnglish ? "Pada" : "பாதம்"} $alpNakPada',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: _cViolet,
                        ),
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

  Widget _buildSouthIndianChart({
    required ChartData chartData,
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required int ageYears,
    required int ageMonths,
    required int ageDays,
  }) {
    const double houseHeight = 64;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _cGoldBorder, width: 2),
      ),
      child: Column(
        children: [
          // Row 0
          Row(
            children: [
              _buildHouseCell(chartData.houseAt(0, 0), houseHeight),
              _buildHouseCell(chartData.houseAt(0, 1), houseHeight),
              _buildHouseCell(chartData.houseAt(0, 2), houseHeight),
              _buildHouseCell(chartData.houseAt(0, 3), houseHeight),
            ],
          ),
          // Rows 1 & 2 + Center
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    _buildHouseCell(chartData.houseAt(1, 0), houseHeight,
                        expanded: false),
                    _buildHouseCell(chartData.houseAt(2, 0), houseHeight,
                        expanded: false),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: _buildCenterBox(
                  alpSignName: alpSignName,
                  alpDeg: alpDeg,
                  alpNakName: alpNakName,
                  alpNakPada: alpNakPada,
                  ageYears: ageYears,
                  ageMonths: ageMonths,
                  ageDays: ageDays,
                  height: houseHeight * 2,
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    _buildHouseCell(chartData.houseAt(1, 3), houseHeight,
                        expanded: false),
                    _buildHouseCell(chartData.houseAt(2, 3), houseHeight,
                        expanded: false),
                  ],
                ),
              ),
            ],
          ),
          // Row 3
          Row(
            children: [
              _buildHouseCell(chartData.houseAt(3, 0), houseHeight),
              _buildHouseCell(chartData.houseAt(3, 1), houseHeight),
              _buildHouseCell(chartData.houseAt(3, 2), houseHeight),
              _buildHouseCell(chartData.houseAt(3, 3), houseHeight),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHouseCell(ChartHouse? house, double height,
      {bool expanded = true}) {
    if (house == null) {
      final empty = Container(height: height, color: Colors.white);
      return expanded ? Expanded(child: empty) : empty;
    }

    final isLagna = house.isLagnaHouse;
    final isSoonya = house.highlightSoonya;

    Color bgColor = Colors.white;
    if (isLagna) {
      bgColor = _cGoldLight;
    } else if (isSoonya) {
      bgColor = _cSoonya;
    }

    final signLabel = isEnglish
        ? house.signName.toUpperCase()
        : AstrologyDisplayMapper.sign(house.signName, isEnglish: false);

    final cellWidget = Container(
      height: height,
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: _cBorder, width: 0.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                signLabel,
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                  color: isLagna ? _cGoldText : _cMutedText,
                ),
              ),
              if (isLagna)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 3, vertical: 0.8),
                  decoration: BoxDecoration(
                    color: _cGold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    isEnglish ? 'LAGNA' : 'லக்னம்',
                    style: const TextStyle(
                      fontSize: 5.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (isSoonya && !isLagna)
                Text(
                  isEnglish ? 'Soonya' : 'சூன்யம்',
                  style: const TextStyle(fontSize: 6, color: _cMutedText),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Wrap(
              spacing: 3,
              runSpacing: 1.5,
              children: house.planets.map((planet) {
                if (planet.isLagna) return const SizedBox.shrink();

                final isAlp = planet.name == 'ALP';
                final degStr = planet.degreeInSign != null
                    ? '${planet.degreeInSign!.floor()}°${((planet.degreeInSign! - planet.degreeInSign!.floor()) * 60).floor().toString().padLeft(2, '0')}\''
                    : '';
                final retroStr = planet.isRetrograde ? '*' : '';

                if (isAlp) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 3, vertical: 0.8),
                    decoration: BoxDecoration(
                      color: _cViolet,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      'ALP $degStr',
                      style: const TextStyle(
                        fontSize: 6.8,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  );
                }

                final pLabel = isEnglish
                    ? planet.englishAbbreviation
                    : _tamilCompactPlanet(planet.name);

                return Text(
                  '$pLabel $degStr$retroStr',
                  style: TextStyle(
                    fontSize: 7.2,
                    fontWeight: FontWeight.w700,
                    color: planet.textRed ? Colors.red.shade800 : _cDarkText,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );

    return expanded ? Expanded(child: cellWidget) : cellWidget;
  }

  Widget _buildCenterBox({
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required int ageYears,
    required int ageMonths,
    required int ageDays,
    required double height,
  }) {
    final curAlpSign = isEnglish
        ? alpSignName
        : AstrologyDisplayMapper.sign(alpSignName, isEnglish: false);
    final curAlpStar = isEnglish
        ? alpNakName
        : AstrologyDisplayMapper.nakshatra(alpNakName, isEnglish: false);
    final curDasha = isEnglish
        ? '${result.currentMahadashaLord} MD / ${result.currentAntardashaLabel}'
        : '${AstrologyDisplayMapper.planet(result.currentMahadashaLord, isEnglish: false)} தசா / ${_tamilDashaLabel(result.currentAntardashaLabel)}';

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _cGoldLight,
        border: Border.all(color: _cGold, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isEnglish ? 'AKSHAYA LAGNA PADDATHI' : 'அட்சய லக்ன பத்ததி',
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: _cPurple,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            isEnglish
                ? 'SOUTH INDIAN RASI CHART (D1)'
                : 'தென்னிந்திய ராசிச் சக்கரம் (D1)',
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: _cGoldText,
            ),
          ),
          const SizedBox(height: 4),
          Container(width: 140, height: 0.8, color: _cGoldBorder),
          const SizedBox(height: 5),
          Text(
            isEnglish
                ? 'Age at Consultation: $ageYears Yrs, $ageMonths Mos, $ageDays Days'
                : 'ஆலோசனை வயது: $ageYears வருடம், $ageMonths மாதம், $ageDays நாள்',
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: _cDarkText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${isEnglish ? "Active ALP Lagna: " : "நடப்பு ALP லக்னம்: "}$curAlpSign (${alpDeg.toStringAsFixed(2)}°)',
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: _cViolet,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${isEnglish ? "ALP Star: " : "ALP நட்சத்திரம்: "}$curAlpStar (${isEnglish ? "Pada" : "பாதம்"} $alpNakPada) • True Node ${isEnglish ? "Lahiri" : "லஹிரி"}',
            style: const TextStyle(fontSize: 7.5, color: _cMutedText),
          ),
          const SizedBox(height: 3),
          Text(
            '${isEnglish ? "Running Dasha: " : "நடப்பு தசா: "}$curDasha',
            style: const TextStyle(fontSize: 7.5, color: _cDarkText),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanetaryDetailsTable() {
    final lagnaLong = result.lagnamResult.longitude ?? 0.0;
    final lagnaSign = result.lagnamResult.ascendantRasi;
    final lagnaDegInSign = ZodiacSign.degreeInSign(lagnaLong);
    final lagnaNak = NakshatraResolver.resolve(lagnaLong);
    final lagnaStarLord = NakshatraLord.planetAtLongitude(lagnaLong);

    final entries = <_GrahaEntry>[
      _GrahaEntry(
        name: isEnglish ? 'Lagna' : 'லக்னம்',
        sign: isEnglish
            ? lagnaSign
            : AstrologyDisplayMapper.sign(lagnaSign, isEnglish: false),
        dms: _formatDms(lagnaDegInSign),
        nakshatra: isEnglish
            ? '${lagnaNak.name}-${lagnaNak.pada}'
            : '${AstrologyDisplayMapper.nakshatra(lagnaNak.name, isEnglish: false)}-${lagnaNak.pada}',
        starLord: isEnglish
            ? lagnaStarLord
            : AstrologyDisplayMapper.planet(lagnaStarLord, isEnglish: false),
        isRetrograde: false,
        isLagna: true,
      ),
    ];

    const planetOrder = [
      'Sun',
      'Moon',
      'Mars',
      'Mercury',
      'Jupiter',
      'Venus',
      'Saturn',
      'Rahu',
      'Ketu',
    ];

    for (final pName in planetOrder) {
      final match = result.planetResult.positions.firstWhere(
        (p) => p.planetName.toLowerCase() == pName.toLowerCase(),
        orElse: () => PlanetPosition(
          planetName: pName,
          signName: 'Aries',
          longitude: 0.0,
          degree: 0.0,
          isRetrograde: false,
        ),
      );

      final pLong = match.longitude ?? 0.0;
      final pDegInSign = ZodiacSign.degreeInSign(pLong);
      final pNak = NakshatraResolver.resolve(pLong);
      final pStarLord = NakshatraLord.planetAtLongitude(pLong);

      entries.add(
        _GrahaEntry(
          name: isEnglish
              ? match.planetName
              : _tamilPlanetName(match.planetName),
          sign: isEnglish
              ? match.signName
              : AstrologyDisplayMapper.sign(match.signName, isEnglish: false),
          dms: _formatDms(pDegInSign),
          nakshatra: isEnglish
              ? '${pNak.name}-${pNak.pada}'
              : '${AstrologyDisplayMapper.nakshatra(pNak.name, isEnglish: false)}-${pNak.pada}',
          starLord: isEnglish
              ? pStarLord
              : AstrologyDisplayMapper.planet(pStarLord, isEnglish: false),
          isRetrograde: match.isRetrograde,
          isLagna: false,
        ),
      );
    }

    final leftCol = entries.take(5).toList();
    final rightCol = entries.skip(5).take(5).toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: _cBorder, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEnglish
                    ? 'PLANETARY POSITIONS & NAKSHATRA COORDINATES'
                    : 'நவகிரக ஸ்புடங்கள் & நட்சத்திர நிலைகள்',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: _cPurple,
                ),
              ),
              Text(
                isEnglish
                    ? 'Ayanamsa: Lahiri (Chitra Paksha)'
                    : 'அயனாம்சம்: லஹிரி (சித்ர பக்ஷம்)',
                style: const TextStyle(fontSize: 7.5, color: _cMutedText),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(height: 0.8, color: _cBorder),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildGrahaTable(leftCol)),
              const SizedBox(width: 12),
              Expanded(child: _buildGrahaTable(rightCol)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGrahaTable(List<_GrahaEntry> entries) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.3),
        1: FlexColumnWidth(2.2),
        2: FlexColumnWidth(2.4),
        3: FlexColumnWidth(2.6),
        4: FlexColumnWidth(1.9),
      },
      children: [
        TableRow(
          decoration: const BoxDecoration(color: _cGoldLight),
          children: [
            _tableHeaderCell(isEnglish ? 'Graha' : 'கிரகம்'),
            _tableHeaderCell(isEnglish ? 'Rasi' : 'ராசி'),
            _tableHeaderCell(isEnglish ? 'Spudam' : 'ஸ்புடம்'),
            _tableHeaderCell(isEnglish ? 'Star (Pada)' : 'நட்சத்திரம்'),
            _tableHeaderCell(isEnglish ? 'Lord' : 'அதிபதி'),
          ],
        ),
        ...entries.map((e) {
          final rowBg =
              e.isLagna ? const Color(0xFFFEF3C7) : Colors.white;
          return TableRow(
            decoration: BoxDecoration(color: rowBg),
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 2.2, horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        e.name,
                        style: TextStyle(
                          fontSize: 7.2,
                          fontWeight: FontWeight.w700,
                          color: e.isLagna ? _cGoldText : _cDarkText,
                        ),
                      ),
                      if (e.isRetrograde)
                        Text(
                          ' (R)',
                          style: TextStyle(
                            fontSize: 6.8,
                            fontWeight: FontWeight.w800,
                            color: Colors.red.shade800,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _tableCell(e.sign),
              _tableCell(e.dms),
              _tableCell(e.nakshatra),
              _tableCell(e.starLord, isBold: true),
            ],
          );
        }),
      ],
    );
  }

  Widget _tableHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5, horizontal: 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 7,
            fontWeight: FontWeight.w800,
            color: _cPurple,
          ),
        ),
      ),
    );
  }

  Widget _tableCell(String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.2, horizontal: 2),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 7.2,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: _cDarkText,
          ),
        ),
      ),
    );
  }

  Widget _buildConsultationSummary({
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
  }) {
    final curAlpSign = isEnglish
        ? alpSignName
        : AstrologyDisplayMapper.sign(alpSignName, isEnglish: false);
    final curAlpStar = isEnglish
        ? alpNakName
        : AstrologyDisplayMapper.nakshatra(alpNakName, isEnglish: false);
    final curDasha = isEnglish
        ? '${result.currentMahadashaLord} Mahadasha • ${result.currentAntardashaLabel}'
        : '${AstrologyDisplayMapper.planet(result.currentMahadashaLord, isEnglish: false)} மகா தசா • ${_tamilDashaLabel(result.currentAntardashaLabel)}';
    final balRem = isEnglish
        ? result.dashaBalanceRemainingLabel
        : _tamilDashaBalance(result.dashaBalanceRemainingLabel);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: _cGoldLight,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: _cGoldBorder, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish
                      ? 'DASHA & PROGRESSION STATUS'
                      : 'தசா & லக்ன கால விவரம்',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: _cPurple,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${isEnglish ? "Active ALP Lagna: " : "நடப்பு ALP லக்னம்: "}$curAlpSign (${alpDeg.toStringAsFixed(2)}°) • $curAlpStar (${isEnglish ? "Pada" : "பாதம்"} $alpNakPada)',
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w700,
                    color: _cViolet,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isEnglish ? "Running Dasha: " : "நடப்பு தசா: "}$curDasha',
                  style: const TextStyle(fontSize: 7.5, color: _cDarkText),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isEnglish ? "Balance Remaining: " : "மீதமுள்ள காலம்: "}$balRem',
                  style: const TextStyle(fontSize: 7.5, color: _cMutedText),
                ),
              ],
            ),
          ),
          Container(width: 0.8, height: 42, color: _cBorder),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish
                      ? 'CONSULTATION & REMARKS'
                      : 'ஆலோசனைக் குறிப்புகள்',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: _cPurple,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(width: 110, height: 0.8, color: _cMutedText),
                        const SizedBox(height: 2),
                        Text(
                          isEnglish
                              ? 'Astrologer Signature'
                              : 'ஜோதிடர் கையொப்பம்',
                          style: const TextStyle(
                            fontSize: 7,
                            color: _cMutedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.only(top: 4),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _cBorder, width: 0.6)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              'ALP Astrology Studio • Precision Mathematical Ephemeris (SE_SIDM_LAHIRI)',
              style: TextStyle(fontSize: 6.8, color: _cMutedText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Authorized Dr. S. Pothuvudaimoorthy ALP Platform • Page 1 of 1',
              style: TextStyle(
                fontSize: 6.8,
                fontWeight: FontWeight.w700,
                color: _cMutedText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Off-screen high-resolution capture of the consultation sheet.
  /// Generates a crystal-clear image with native HarfBuzz Tamil shaping.
  static Future<Uint8List?> captureSheetImage({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return null;

    final boundaryKey = GlobalKey();
    const sheetWidth = 794.0;
    const sheetHeight = 1123.0; // A4 aspect ratio ~1:1.414

    final sheetWidget = AlpConsultationSheet(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
      showRasiPlanetDegrees: showRasiPlanetDegrees,
      showAlpDurationRanges: showAlpDurationRanges,
    );

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        return Positioned(
          left: 0,
          top: 0,
          child: Opacity(
            opacity: 0.01,
            child: IgnorePointer(
              child: Theme(
                data: AppTheme.light(isEnglish: isEnglish),
                child: Material(
                  color: Colors.white,
                  child: SizedBox(
                    width: sheetWidth,
                    height: sheetHeight,
                    child: RepaintBoundary(
                      key: boundaryKey,
                      child: sheetWidget,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    try {
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await WidgetsBinding.instance.endOfFrame;

      for (var attempt = 0; attempt < 5; attempt++) {
        final render = boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
        if (render == null || !render.hasSize || render.size.isEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 80));
          await WidgetsBinding.instance.endOfFrame;
          continue;
        }

        try {
          final image = await render.toImage(pixelRatio: 2.5);
          try {
            final byteData =
                await image.toByteData(format: ui.ImageByteFormat.png);
            final bytes = byteData?.buffer.asUint8List();
            if (bytes != null && bytes.isNotEmpty) {
              return bytes;
            }
          } finally {
            image.dispose();
          }
        } catch (_) {}

        await Future<void>.delayed(const Duration(milliseconds: 80));
        await WidgetsBinding.instance.endOfFrame;
      }
      return null;
    } finally {
      entry.remove();
    }
  }
}

class _GrahaEntry {
  const _GrahaEntry({
    required this.name,
    required this.sign,
    required this.dms,
    required this.nakshatra,
    required this.starLord,
    required this.isRetrograde,
    required this.isLagna,
  });

  final String name;
  final String sign;
  final String dms;
  final String nakshatra;
  final String starLord;
  final bool isRetrograde;
  final bool isLagna;
}
