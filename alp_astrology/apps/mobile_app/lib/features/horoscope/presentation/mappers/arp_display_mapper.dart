import 'package:alp_engine/alp_engine.dart';

import 'astrology_display_mapper.dart';

/// UI labels for [AlpArpResult] on the ARP tab.
abstract final class ArpDisplayMapper {
  /// Banner line: "Age: 51y 06m 10d, ARP in Punarvasu star, 4 pada".
  static String statusLine({
    required AgeResult age,
    required AlpArpResult arpResult,
    required bool isEnglish,
  }) {
    final nakshatra = NakshatraResolver.resolve(arpResult.arpLongitude);
    final star = AstrologyDisplayMapper.nakshatra(
      nakshatra.name,
      isEnglish: isEnglish,
    );
    final ageLabel = _ageLabel(age, isEnglish: isEnglish);

    if (isEnglish) {
      return 'Age: $ageLabel, ARP in $star star, ${nakshatra.pada} pada';
    }
    return 'வயது: $ageLabel, ARP $star நட்சத்திரம், ${nakshatra.pada}-ஆம் பாதம்';
  }

  static String _ageLabel(AgeResult age, {required bool isEnglish}) {
    final y = age.years;
    final m = age.months;
    final d = age.days;
    if (isEnglish) {
      return '${y}y ${m.toString().padLeft(2, '0')}m ${d.toString().padLeft(2, '0')}d';
    }
    return '${y}ஆ ${m}மா ${d}நா';
  }
}
