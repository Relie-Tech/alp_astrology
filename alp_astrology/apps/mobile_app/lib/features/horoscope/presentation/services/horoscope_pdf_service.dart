import 'dart:typed_data';

import '../../engine/models/planet_position_calculation_result.dart' show PlanetPosition;
import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart' show BuildContext;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/utils/nakshatra_lord.dart';
import '../../engine/utils/zodiac_sign.dart';
import '../mappers/chart_data_mapper.dart';
import '../models/chart_data.dart';
import '../models/chart_house.dart';

/// High-Definition A4 PDF Generation and Printing Service for ALP Astrology.
///
/// Produces a luxury, publication-grade client consultation document
/// featuring the South Indian Rasi Chart, planetary coordinates,
/// running dasha timeline, astrologer signature block, and official ALP logo watermark.
/// (The confidential ALP 5-Rules taught to students are intentionally excluded from client printouts.)
abstract final class HoroscopePdfService {
  // Brand color tokens tailored for PDF rendering
  static const PdfColor _cPurple = PdfColor.fromInt(0xFF2E1045);
  static const PdfColor _cGold = PdfColor.fromInt(0xFFD97706);
  static const PdfColor _cGoldBorder = PdfColor.fromInt(0xFFF59E0B);
  static const PdfColor _cGoldLight = PdfColor.fromInt(0xFFFFFBEB);
  static const PdfColor _cGoldText = PdfColor.fromInt(0xFFB45309);
  static const PdfColor _cDarkText = PdfColor.fromInt(0xFF1E293B);
  static const PdfColor _cMutedText = PdfColor.fromInt(0xFF64748B);
  static const PdfColor _cBorder = PdfColor.fromInt(0xFFCBD5E1);
  static const PdfColor _cSoonya = PdfColor.fromInt(0xFFF1F5F9);
  static const PdfColor _cViolet = PdfColor.fromInt(0xFF7C3AED);

  /// Generates the PDF document bytes.
  static Future<Uint8List> generateKundaliPdfBytes({
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final pdf = pw.Document(
      title: 'ALP Astrology Report - ${birthDetails.name}',
      author: 'Dr. S. Pothuvudaimoorthy (ALP Astrology)',
      creator: 'ALP Astrology Studio',
      subject: 'Akshaya Lagna Paddathi Astrological Consultation Chart',
    );

    // Font loading with robust offline fallback
    pw.Font font;
    pw.Font fontBold;
    try {
      if (!isEnglish) {
        font = await PdfGoogleFonts.notoSansTamilRegular();
        fontBold = await PdfGoogleFonts.notoSansTamilBold();
      } else {
        font = await PdfGoogleFonts.robotoRegular();
        fontBold = await PdfGoogleFonts.robotoBold();
      }
    } catch (_) {
      font = pw.Font.helvetica();
      fontBold = pw.Font.helveticaBold();
    }

    // Logo asset loading with silent fallback
    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/alp_logo.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (_) {}

    // 1. Ephemeris & Progression Calculations
    final birthLagnaLong = result.lagnamResult.longitude ?? 0.0;
    final alpLong = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLong,
      birthDateTime: birthDetails.dateTimeOfBirth,
      moment: eventMoment,
    );
    final alpSignName = ZodiacSign.nameForLongitude(alpLong);
    final alpDeg = ZodiacSign.degreeInSign(alpLong);
    final alpNak = NakshatraResolver.resolve(alpLong);

    // 2. Age computation at event moment
    final ageTotalDays = eventMoment.difference(birthDetails.dateTimeOfBirth).inDays;
    final ageYears = ageTotalDays ~/ 365;
    final ageMonths = (ageTotalDays % 365) ~/ 30;
    final ageDays = (ageTotalDays % 365) % 30;

    // 3. Map Chart Data for the 4x4 South Indian Grid
    final chartData = ChartDataMapper.fromHoroscopeResult(
      result,
      type: ChartType.rasi,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        build: (pw.Context ctx) {
          return pw.Stack(
            children: [
              // 1. CENTER WATERMARK: OFFICIAL ALP LOGO
              pw.Positioned.fill(
                child: pw.Center(
                  child: pw.Opacity(
                    opacity: 0.075,
                    child: logoImage != null
                        ? pw.Image(
                            logoImage,
                            width: 330,
                            height: 330,
                          )
                        : pw.Text(
                            'ALP ASTROLOGY',
                            style: pw.TextStyle(
                              font: fontBold,
                              fontSize: 34,
                              color: _cPurple,
                            ),
                          ),
                  ),
                ),
              ),

              // 2. MAIN DOCUMENT CONTENT
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // HEADER BANNER
                  _buildHeaderBanner(logoImage, font, fontBold, eventMoment),
                  pw.SizedBox(height: 8),

                  // CLIENT & METADATA BAR
                  _buildMetadataBar(
                    birthDetails: birthDetails,
                    result: result,
                    alpSignName: alpSignName,
                    alpDeg: alpDeg,
                    alpNakName: alpNak.name,
                    alpNakPada: alpNak.pada,
                    font: font,
                    fontBold: fontBold,
                  ),
                  pw.SizedBox(height: 10),

                  // SOUTH INDIAN RASI CHART (4x4 Grid)
                  _buildSouthIndianChart(
                    chartData: chartData,
                    birthDetails: birthDetails,
                    result: result,
                    alpSignName: alpSignName,
                    alpDeg: alpDeg,
                    alpNakName: alpNak.name,
                    alpNakPada: alpNak.pada,
                    ageYears: ageYears,
                    ageMonths: ageMonths,
                    ageDays: ageDays,
                    font: font,
                    fontBold: fontBold,
                  ),
                  pw.SizedBox(height: 10),

                  // PLANETARY POSITIONS (SPUDAM) & NAKSHATRAS TABLE (Client Coordinates)
                  _buildPlanetaryDetailsTable(
                    result: result,
                    font: font,
                    fontBold: fontBold,
                    isEnglish: isEnglish,
                  ),
                  pw.SizedBox(height: 8),

                  // CONSULTATION & RUNNING DASHA SUMMARY
                  _buildConsultationSummary(
                    result: result,
                    alpSignName: alpSignName,
                    alpDeg: alpDeg,
                    alpNakName: alpNak.name,
                    alpNakPada: alpNak.pada,
                    font: font,
                    fontBold: fontBold,
                    isEnglish: isEnglish,
                  ),

                  pw.Spacer(),

                  // FOOTER
                  _buildFooter(font, fontBold),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Displays the native print / save dialog.
  static Future<void> printKundaliReport({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final bytes = await generateKundaliPdfBytes(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
      showRasiPlanetDegrees: showRasiPlanetDegrees,
      showAlpDurationRanges: showAlpDurationRanges,
    );

    final safeName = birthDetails.name
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .toLowerCase();

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => bytes,
      name: 'ALP_Horoscope_${safeName.isEmpty ? "report" : safeName}.pdf',
    );
  }

  /// Shares the PDF via WhatsApp / System Share Sheet.
  static Future<void> shareKundaliPdf({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final bytes = await generateKundaliPdfBytes(
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
      showRasiPlanetDegrees: showRasiPlanetDegrees,
      showAlpDurationRanges: showAlpDurationRanges,
    );

    final safeName = birthDetails.name
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .toLowerCase();

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'ALP_Horoscope_${safeName.isEmpty ? "report" : safeName}.pdf',
    );
  }

  // =========================================================================
  // SUB-BUILDERS
  // =========================================================================

  static pw.Widget _buildHeaderBanner(
    pw.MemoryImage? logoImage,
    pw.Font font,
    pw.Font fontBold,
    DateTime eventMoment,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const pw.BoxDecoration(
        color: _cPurple,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Row(
            children: [
              if (logoImage != null)
                pw.Container(
                  width: 36,
                  height: 36,
                  margin: const pw.EdgeInsets.only(right: 10),
                  child: pw.Image(logoImage),
                ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'ALP ASTROLOGY',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 14,
                      color: PdfColors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 1),
                  pw.Text(
                    'Akshaya Lagna Paddhati • Scientific Precision Astrological System',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 7.5,
                      color: const PdfColor.fromInt(0xFFE9D5FF),
                    ),
                  ),
                  pw.Text(
                    'Founder: Dr. S. Pothuvudaimoorthy • Certified Consultation Horoscope',
                    style: pw.TextStyle(
                      font: font,
                      fontSize: 6.5,
                      color: const PdfColor.fromInt(0xFFFDE68A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: const pw.BoxDecoration(
                  color: _cGold,
                  borderRadius: pw.BorderRadius.all(pw.Radius.circular(3)),
                ),
                child: pw.Text(
                  'OFFICIAL CHART',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 7,
                    color: PdfColors.white,
                  ),
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                'Date: ${_formatDate(eventMoment)}',
                style: pw.TextStyle(
                  font: font,
                  fontSize: 7,
                  color: const PdfColor.fromInt(0xFFF3E8FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildMetadataBar({
    required BirthDetails birthDetails,
    required HoroscopeResult result,
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required pw.Font font,
    required pw.Font fontBold,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        color: _cGoldLight,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
        border: pw.Border.all(color: _cGoldBorder, width: 0.8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Text(
                    'Name: ',
                    style: pw.TextStyle(font: font, fontSize: 8, color: _cMutedText),
                  ),
                  pw.Text(
                    birthDetails.name,
                    style: pw.TextStyle(font: fontBold, fontSize: 9.5, color: _cPurple),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    '(${birthDetails.gender.name.toUpperCase()})',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cMutedText),
                  ),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                children: [
                  pw.Text(
                    'Birth: ',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cMutedText),
                  ),
                  pw.Text(
                    '${_formatDate(birthDetails.dateTimeOfBirth)} ${_formatTime(birthDetails.dateTimeOfBirth)}',
                    style: pw.TextStyle(font: fontBold, fontSize: 7.5, color: _cDarkText),
                  ),
                  pw.SizedBox(width: 6),
                  pw.Text(
                    '• Place: ${birthDetails.city}, ${birthDetails.state}',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cDarkText),
                  ),
                ],
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Row(
                children: [
                  pw.Text(
                    'Janma Lagna: ',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cMutedText),
                  ),
                  pw.Text(
                    '${result.lagnam} (${result.ascendantDegree?.toStringAsFixed(1) ?? '—'}°)',
                    style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cGoldText),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    'Janma Star: ',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cMutedText),
                  ),
                  pw.Text(
                    result.nakshatraLabel,
                    style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cDarkText),
                  ),
                ],
              ),
              pw.SizedBox(height: 2),
              pw.Row(
                children: [
                  pw.Text(
                    'Current ALP Lagna: ',
                    style: pw.TextStyle(font: font, fontSize: 7.5, color: _cMutedText),
                  ),
                  pw.Text(
                    '$alpSignName (${alpDeg.toStringAsFixed(1)}°) • $alpNakName Pada $alpNakPada',
                    style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cViolet),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSouthIndianChart({
    required ChartData chartData,
    required BirthDetails birthDetails,
    required HoroscopeResult result,
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required int ageYears,
    required int ageMonths,
    required int ageDays,
    required pw.Font font,
    required pw.Font fontBold,
  }) {
    const double houseHeight = 62;

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _cGoldBorder, width: 2),
      ),
      child: pw.Column(
        children: [
          // Row 0: Meena, Mesha, Vrishabha, Mithuna
          pw.Row(
            children: [
              _buildHouseCell(chartData.houseAt(0, 0), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(0, 1), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(0, 2), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(0, 3), houseHeight, font, fontBold),
            ],
          ),

          // Middle Section (Rows 1 & 2): Left (Kumbha/Makara), Center Box (Merged 2x2), Right (Karka/Simha)
          pw.Row(
            children: [
              // Left Column (flex 1)
              pw.Expanded(
                flex: 1,
                child: pw.Column(
                  children: [
                    _buildHouseCell(chartData.houseAt(1, 0), houseHeight, font, fontBold, expanded: false),
                    _buildHouseCell(chartData.houseAt(2, 0), houseHeight, font, fontBold, expanded: false),
                  ],
                ),
              ),
              // Center Box (flex 2)
              pw.Expanded(
                flex: 2,
                child: _buildCenterBox(
                  birthDetails: birthDetails,
                  result: result,
                  alpSignName: alpSignName,
                  alpDeg: alpDeg,
                  alpNakName: alpNakName,
                  alpNakPada: alpNakPada,
                  ageYears: ageYears,
                  ageMonths: ageMonths,
                  ageDays: ageDays,
                  height: houseHeight * 2,
                  font: font,
                  fontBold: fontBold,
                ),
              ),
              // Right Column (flex 1)
              pw.Expanded(
                flex: 1,
                child: pw.Column(
                  children: [
                    _buildHouseCell(chartData.houseAt(1, 3), houseHeight, font, fontBold, expanded: false),
                    _buildHouseCell(chartData.houseAt(2, 3), houseHeight, font, fontBold, expanded: false),
                  ],
                ),
              ),
            ],
          ),

          // Row 3: Dhanu, Vrischika, Tula, Kanya
          pw.Row(
            children: [
              _buildHouseCell(chartData.houseAt(3, 0), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(3, 1), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(3, 2), houseHeight, font, fontBold),
              _buildHouseCell(chartData.houseAt(3, 3), houseHeight, font, fontBold),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildHouseCell(
    ChartHouse? house,
    double height,
    pw.Font font,
    pw.Font fontBold, {
    bool expanded = true,
  }) {
    if (house == null) {
      final empty = pw.Container(height: height, color: PdfColors.white);
      return expanded ? pw.Expanded(child: empty) : empty;
    }

    final isLagna = house.isLagnaHouse;
    final isSoonya = house.highlightSoonya;

    PdfColor bgColor = PdfColors.white;
    if (isLagna) {
      bgColor = _cGoldLight;
    } else if (isSoonya) {
      bgColor = _cSoonya;
    }

    final cellWidget = pw.Container(
      height: height,
      padding: const pw.EdgeInsets.all(3),
      decoration: pw.BoxDecoration(
        color: bgColor,
        border: pw.Border.all(color: _cBorder, width: 0.6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Cell Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                house.signName.toUpperCase(),
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 6.5,
                  color: isLagna ? _cGoldText : _cMutedText,
                ),
              ),
              if (isLagna)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.5),
                  decoration: const pw.BoxDecoration(
                    color: _cGold,
                    borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
                  ),
                  child: pw.Text(
                    'LAGNA',
                    style: pw.TextStyle(font: fontBold, fontSize: 5, color: PdfColors.white),
                  ),
                ),
              if (isSoonya && !isLagna)
                pw.Text(
                  'Soonya',
                  style: pw.TextStyle(font: font, fontSize: 5.5, color: _cMutedText),
                ),
            ],
          ),
          pw.SizedBox(height: 2),

          // Planets in this House
          pw.Expanded(
            child: pw.Wrap(
              spacing: 3,
              runSpacing: 1.5,
              children: house.planets.map((planet) {
                final isAlp = planet.name == 'ALP';
                final isPlLagna = planet.isLagna;
                if (isPlLagna) return pw.SizedBox(); // handled by cell badge

                final degStr = planet.degreeInSign != null
                    ? '${planet.degreeInSign!.floor()}°${((planet.degreeInSign! - planet.degreeInSign!.floor()) * 60).floor().toString().padLeft(2, '0')}\''
                    : '';
                final retroStr = planet.isRetrograde ? '(R)' : '';

                if (isAlp) {
                  return pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.5),
                    decoration: const pw.BoxDecoration(
                      color: _cViolet,
                      borderRadius: pw.BorderRadius.all(pw.Radius.circular(2)),
                    ),
                    child: pw.Text(
                      'ALP $degStr',
                      style: pw.TextStyle(font: fontBold, fontSize: 6.5, color: PdfColors.white),
                    ),
                  );
                }

                return pw.Text(
                  '${planet.englishAbbreviation} $degStr$retroStr',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 7,
                    color: planet.textRed ? PdfColors.red800 : _cDarkText,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );

    return expanded ? pw.Expanded(child: cellWidget) : cellWidget;
  }

  static pw.Widget _buildCenterBox({
    required BirthDetails birthDetails,
    required HoroscopeResult result,
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required int ageYears,
    required int ageMonths,
    required int ageDays,
    required double height,
    required pw.Font font,
    required pw.Font fontBold,
  }) {
    return pw.Container(
      height: height,
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: _cGoldLight,
        border: pw.Border.all(color: _cGold, width: 1.5),
      ),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            'AKSHAYA LAGNA PADDATHI',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 10,
              color: _cPurple,
              letterSpacing: 0.5,
            ),
          ),
          pw.Text(
            'SOUTH INDIAN RASI CHART (D1)',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 7.5,
              color: _cGoldText,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Container(width: 140, height: 0.5, color: _cGoldBorder),
          pw.SizedBox(height: 5),

          pw.Text(
            'Age at Consultation: $ageYears Yrs, $ageMonths Mos, $ageDays Days',
            style: pw.TextStyle(font: fontBold, fontSize: 7.5, color: _cDarkText),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Active ALP Lagna: $alpSignName (${alpDeg.toStringAsFixed(2)}°)',
            style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cViolet),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'ALP Star: $alpNakName (Pada $alpNakPada) • True Node Lahiri',
            style: pw.TextStyle(font: font, fontSize: 7, color: _cMutedText),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            'Running Dasha: ${result.currentMahadashaLord} MD / ${result.currentAntardashaLabel}',
            style: pw.TextStyle(font: font, fontSize: 7, color: _cDarkText),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // PLANETARY POSITIONS (SPUDAM) & NAKSHATRA COORDINATES TABLE
  // =========================================================================

  static String _formatDms(double deg) {
    final d = deg.floor();
    final m = ((deg - d) * 60).floor();
    final s = ((((deg - d) * 60) - m) * 60).round();
    return "$d°${m.toString().padLeft(2, '0')}'${s.toString().padLeft(2, '0')}\"";
  }

  static pw.Widget _buildPlanetaryDetailsTable({
    required HoroscopeResult result,
    required pw.Font font,
    required pw.Font fontBold,
    required bool isEnglish,
  }) {
    final lagnaLong = result.lagnamResult.longitude ?? 0.0;
    final lagnaSign = result.lagnamResult.ascendantRasi;
    final lagnaDegInSign = ZodiacSign.degreeInSign(lagnaLong);
    final lagnaNak = NakshatraResolver.resolve(lagnaLong);
    final lagnaStarLord = NakshatraLord.planetAtLongitude(lagnaLong);

    // Collect all 10 entries (Lagna + 9 planets in traditional order)
    final entries = <_GrahaCoordEntry>[
      _GrahaCoordEntry(
        name: isEnglish ? 'Lagna' : 'லக்னம்',
        sign: lagnaSign,
        dms: _formatDms(lagnaDegInSign),
        nakshatra: '${lagnaNak.name}-${lagnaNak.pada}',
        starLord: lagnaStarLord,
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
        _GrahaCoordEntry(
          name: isEnglish ? match.planetName : _tamilPlanetName(match.planetName),
          sign: match.signName,
          dms: _formatDms(pDegInSign),
          nakshatra: '${pNak.name}-${pNak.pada}',
          starLord: pStarLord,
          isRetrograde: match.isRetrograde,
          isLagna: false,
        ),
      );
    }

    final leftCol = entries.take(5).toList();
    final rightCol = entries.skip(5).take(5).toList();

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
        border: pw.Border.all(color: _cBorder, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                isEnglish
                    ? 'PLANETARY POSITIONS & NAKSHATRA COORDINATES'
                    : 'நவகிரக ஸ்புடங்கள் & நட்சத்திர நிலைகள்',
                style: pw.TextStyle(font: fontBold, fontSize: 8.5, color: _cPurple),
              ),
              pw.Text(
                'Ayanamsa: Lahiri (Chitra Paksha)',
                style: pw.TextStyle(font: font, fontSize: 7, color: _cMutedText),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 0.5, color: _cBorder),
          pw.SizedBox(height: 4),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _buildGrahaSubTable(leftCol, font, fontBold, isEnglish),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: _buildGrahaSubTable(rightCol, font, fontBold, isEnglish),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildGrahaSubTable(
    List<_GrahaCoordEntry> entries,
    pw.Font font,
    pw.Font fontBold,
    bool isEnglish,
  ) {
    return pw.Table(
      columnWidths: const {
        0: pw.FlexColumnWidth(2.2),
        1: pw.FlexColumnWidth(2.2),
        2: pw.FlexColumnWidth(2.4),
        3: pw.FlexColumnWidth(2.6),
        4: pw.FlexColumnWidth(1.8),
      },
      children: [
        // Table Header
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _cGoldLight),
          children: [
            _buildTableHeaderCell(isEnglish ? 'Graha' : 'கிரகம்', fontBold),
            _buildTableHeaderCell(isEnglish ? 'Rasi' : 'ராசி', fontBold),
            _buildTableHeaderCell(isEnglish ? 'Spudam' : 'ஸ்புடம்', fontBold),
            _buildTableHeaderCell(isEnglish ? 'Star (Pada)' : 'நட்சத்திரம்', fontBold),
            _buildTableHeaderCell(isEnglish ? 'Lord' : 'அதிபதி', fontBold),
          ],
        ),
        // Table Rows
        ...entries.map((e) {
          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: e.isLagna ? const PdfColor.fromInt(0xFFFEF3C7) : PdfColors.white,
            ),
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                child: pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text(
                      e.name,
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 6.8,
                        color: e.isLagna ? _cGoldText : _cDarkText,
                      ),
                    ),
                    if (e.isRetrograde)
                      pw.Text(
                        ' (R)',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 6.5,
                          color: PdfColors.red800,
                        ),
                      ),
                  ],
                ),
              ),
              _buildTableCell(e.sign, font),
              _buildTableCell(e.dms, font),
              _buildTableCell(e.nakshatra, font),
              _buildTableCell(e.starLord, fontBold),
            ],
          );
        }),
      ],
    );
  }

  static pw.Widget _buildTableHeaderCell(String text, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: fontBold, fontSize: 6.5, color: _cPurple),
      ),
    );
  }

  static pw.Widget _buildTableCell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: 6.8, color: _cDarkText),
      ),
    );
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
      default:
        return english;
    }
  }

  // =========================================================================
  // CONSULTATION & RUNNING DASHA SUMMARY BLOCK
  // =========================================================================

  static pw.Widget _buildConsultationSummary({
    required HoroscopeResult result,
    required String alpSignName,
    required double alpDeg,
    required String alpNakName,
    required int alpNakPada,
    required pw.Font font,
    required pw.Font fontBold,
    required bool isEnglish,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: pw.BoxDecoration(
        color: _cGoldLight,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
        border: pw.Border.all(color: _cGoldBorder, width: 0.8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Left: Running Dasha & Progression Status
          pw.Expanded(
            flex: 6,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  isEnglish ? 'DASHA & PROGRESSION STATUS' : 'தசா & லக்ன கால விவரம்',
                  style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cPurple),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  'Active ALP Lagna: $alpSignName (${alpDeg.toStringAsFixed(2)}°) • $alpNakName (Pada $alpNakPada)',
                  style: pw.TextStyle(font: fontBold, fontSize: 7, color: _cViolet),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Running Dasha: ${result.currentMahadashaLord} Mahadasha • ${result.currentAntardashaLabel}',
                  style: pw.TextStyle(font: font, fontSize: 7, color: _cDarkText),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Balance Remaining: ${result.dashaBalanceRemainingLabel}',
                  style: pw.TextStyle(font: font, fontSize: 7, color: _cMutedText),
                ),
              ],
            ),
          ),
          pw.Container(width: 0.8, height: 42, color: _cBorder),
          pw.SizedBox(width: 10),

          // Right: Astrologer Signature / Remarks space
          pw.Expanded(
            flex: 5,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  isEnglish ? 'CONSULTATION & REMARKS' : 'ஆலோசனைக் குறிப்புகள்',
                  style: pw.TextStyle(font: fontBold, fontSize: 8, color: _cPurple),
                ),
                pw.SizedBox(height: 16),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Container(width: 110, height: 0.6, color: _cDarkText),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          isEnglish ? 'Astrologer Signature' : 'ஜோதிடர் கையொப்பம்',
                          style: pw.TextStyle(font: font, fontSize: 6.5, color: _cMutedText),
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

  static pw.Widget _buildFooter(pw.Font font, pw.Font fontBold) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _cBorder, width: 0.8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'ALP Astrology Studio • Precision Mathematical Ephemeris (SE_SIDM_LAHIRI)',
            style: pw.TextStyle(font: font, fontSize: 7, color: _cMutedText),
          ),
          pw.Text(
            'Authorized Dr. S. Pothuvudaimoorthy ALP Platform • Page 1 of 1',
            style: pw.TextStyle(font: fontBold, fontSize: 7, color: _cMutedText),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HELPERS
  // =========================================================================

  static String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    return '$d/$m/$y';
  }

  static String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$h12:$m $period';
  }
}

/// Planetary position item for the PDF coordinates table.
class _GrahaCoordEntry {
  final String name;
  final String sign;
  final String dms;
  final String nakshatra;
  final String starLord;
  final bool isRetrograde;
  final bool isLagna;

  _GrahaCoordEntry({
    required this.name,
    required this.sign,
    required this.dms,
    required this.nakshatra,
    required this.starLord,
    this.isRetrograde = false,
    this.isLagna = false,
  });
}
