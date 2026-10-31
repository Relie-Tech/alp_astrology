import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/services/alp_share_image_service.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../widgets/alp_consultation_sheet.dart';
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
  }) async {
    final safeName = result.clientName
        .trim()
        .replaceAll(RegExp(r'[^\w\-]+'), '_')
        .toLowerCase();
    final fileName =
        'alp_kundali_${safeName.isEmpty ? 'report' : safeName}.png';

    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          isEnglish ? 'Preparing share image…' : 'பகிர்வு படம் தயாராகிறது…',
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    // 1. High-definition A4 consultation sheet capture
    Uint8List? bytes = await AlpConsultationSheet.captureSheetImage(
      context: context,
      result: result,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
      showRasiPlanetDegrees: showRasiPlanetDegrees,
      showAlpDurationRanges: showAlpDurationRanges,
    );

    // 2. Fallback to widget capture if sheet capture returned null
    bytes ??= await AlpShareImageService.captureWidgetPng(
      context: context,
      report: HoroscopeShareReport(
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        showRasiPlanetDegrees: showRasiPlanetDegrees,
        showAlpDurationRanges: showAlpDurationRanges,
      ),
    );

    if (bytes == null || bytes.isEmpty) {
      if (context.mounted) {
        messenger?.hideCurrentSnackBar();
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              isEnglish
                  ? 'Unable to capture chart image.'
                  : 'சக்கரப் படத்தை உருவாக்க முடியவில்லை.',
            ),
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;

    await AlpShareImageService.shareBytesAsPng(
      context: context,
      bytes: bytes,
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
