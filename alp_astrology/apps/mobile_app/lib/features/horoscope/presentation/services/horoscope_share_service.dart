import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/services/alp_share_image_service.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../widgets/horoscope_share_report.dart';

/// Captures the Kundali report as a PNG and opens the system share sheet.
abstract final class HoroscopeShareService {
  static Future<void> shareKundaliReport({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) {
    final safeName = result.clientName
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .toLowerCase();
    final fileName =
        'alp_kundali_${safeName.isEmpty ? 'report' : safeName}.png';

    return AlpShareImageService.shareWidgetAsPng(
      context: context,
      report: HoroscopeShareReport(
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        showRasiPlanetDegrees: showRasiPlanetDegrees,
        showAlpDurationRanges: showAlpDurationRanges,
      ),
      fileName: fileName,
      subject: isEnglish ? 'ALP Kundali' : 'ALP குண்டலி',
      text: isEnglish
          ? '${AppConstants.appName} — Kundali for ${result.clientName}'
          : '${AppConstants.appName} — ${result.clientName} குண்டலி',
      isEnglish: isEnglish,
      logName: 'HoroscopeShareService',
    );
  }
}
