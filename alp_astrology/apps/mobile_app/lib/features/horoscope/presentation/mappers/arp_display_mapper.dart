import 'package:alp_engine/alp_engine.dart';

import 'astrology_display_mapper.dart';

/// UI labels for [AlpArpResult] on the ARP tab.
abstract final class ArpDisplayMapper {
  /// Banner above the rasi chart: nakshatra + pada only.
  static String statusLine({
    required AlpArpResult arpResult,
    required bool isEnglish,
  }) {
    final nakshatra = NakshatraResolver.resolve(arpResult.arpLongitude);
    final star = AstrologyDisplayMapper.nakshatra(
      nakshatra.name,
      isEnglish: isEnglish,
    );
    if (isEnglish) {
      return '$star Star ${nakshatra.pada} Pada';
    }
    return '$star நட்சத்திரம் ${nakshatra.pada}-ஆம் பாதம்';
  }
}
