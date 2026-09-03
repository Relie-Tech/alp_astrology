import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/constants.dart';
import '../../../../shared/services/alp_share_image_service.dart';
import '../widgets/panchangam_share_report.dart';

/// Captures the day's Panchangam as a PNG and opens the system share sheet.
abstract final class PanchangamShareService {
  static final DateFormat _fileDate = DateFormat('yyyyMMdd');

  static Future<void> shareDayReport({
    required BuildContext context,
    required PanchangamDayResult result,
    required DateTime selectedDate,
    required String placeLabel,
    required bool isEnglish,
  }) {
    final dateStamp = _fileDate.format(selectedDate);
    return AlpShareImageService.shareWidgetAsPng(
      context: context,
      report: PanchangamShareReport(
        result: result,
        selectedDate: selectedDate,
        placeLabel: placeLabel,
        isEnglish: isEnglish,
      ),
      fileName: 'alp_panchangam_$dateStamp.png',
      subject: isEnglish ? 'ALP Panchangam' : 'ALP பஞ்சாங்கம்',
      text: isEnglish
          ? '${AppConstants.appName} — Panchangam'
          : '${AppConstants.appName} — பஞ்சாங்கம்',
      isEnglish: isEnglish,
      logName: 'PanchangamShareService',
    );
  }
}
