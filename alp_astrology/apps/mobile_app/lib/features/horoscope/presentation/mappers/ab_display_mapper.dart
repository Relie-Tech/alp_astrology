import 'package:alp_engine/alp_engine.dart';
import 'package:intl/intl.dart';

import '../../engine/utils/zodiac_sign.dart';
import 'astrology_display_mapper.dart';

/// UI labels for [AlpAbResult] on the AB tab.
abstract final class AbDisplayMapper {
  static final DateFormat _rangeFormat = DateFormat('dd-MMM-yyyy HH:mm:ss');

  /// Banner line: "AB is மிதுனம், 12-JUN-2026 … to 16-JUL-2026 …".
  static String statusLine({
    required AlpAbResult abResult,
    required bool isEnglish,
  }) {
    final rashiEnglish = ZodiacSign.names[abResult.activeRashiIndex];
    final sign = AstrologyDisplayMapper.sign(
      rashiEnglish,
      isEnglish: isEnglish,
    );
    final from = _rangeFormat.format(abResult.slotStartTime).toUpperCase();
    final to = _rangeFormat.format(abResult.slotEndTime).toUpperCase();

    if (isEnglish) {
      return 'AB is $sign, $from to $to';
    }
    return 'AB is $sign, $from to $to';
  }
}
