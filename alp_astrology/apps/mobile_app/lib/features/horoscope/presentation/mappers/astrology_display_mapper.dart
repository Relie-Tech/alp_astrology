/// Tamil / English display labels for charts, planets, and overview fields.
abstract final class AstrologyDisplayMapper {
  static const Map<String, String> _tamilSigns = <String, String>{
    'Mesha': 'மேஷம்',
    'Vrishabha': 'ரிஷபம்',
    'Mithuna': 'மிதுனம்',
    'Karka': 'கடகம்',
    'Simha': 'சிம்மம்',
    'Kanya': 'கன்னி',
    'Tula': 'துலாம்',
    'Vrischika': 'விருச்சிகம்',
    'Dhanu': 'தனுசு',
    'Makara': 'மகரம்',
    'Kumbha': 'கும்பம்',
    'Meena': 'மீனம்',
  };

  static const Map<String, String> _tamilPlanets = <String, String>{
    'Lagna': 'லக்னம்',
    'Sun': 'சூரியன்',
    'Moon': 'சந்திரன்',
    'Mars': 'செவ்வாய்',
    'Mercury': 'புதன்',
    'Jupiter': 'குரு',
    'Venus': 'சுக்கிரன்',
    'Saturn': 'சனி',
    'Rahu': 'ராகு',
    'Ketu': 'கேது',
    'Mandi': 'மாந்தி',
    'Maandhi': 'மாந்தி',
  };

  /// Short graha labels for the chart summary table (reference ALP layout).
  static const Map<String, String> _tamilCompactPlanets = <String, String>{
    'ALP': 'ALP',
    'AB': 'AB',
    'ARP': 'ARP',
    'Lagna': 'லக்னம்',
    'Sun': 'சூரி',
    'Moon': 'சந்',
    'Mars': 'செவ்',
    'Mercury': 'புத',
    'Jupiter': 'குரு',
    'Venus': 'சுக்',
    'Saturn': 'சனி',
    'Rahu': 'ராகு',
    'Ketu': 'கேது',
    'Mandi': 'மாந்தி',
    'Maandhi': 'மாந்தி',
  };

  static const Map<String, String> _englishCompactPlanets = <String, String>{
    'ALP': 'ALP',
    'AB': 'AB',
    'ARP': 'ARP',
    'Lagna': 'Lag',
    'Sun': 'Sun',
    'Moon': 'Moon',
    'Mars': 'Mars',
    'Mercury': 'Merc',
    'Jupiter': 'Jup',
    'Venus': 'Venus',
    'Saturn': 'Sat',
    'Rahu': 'Rahu',
    'Ketu': 'Ketu',
    'Mandi': 'Mandi',
    'Maandhi': 'Mandi',
  };

  static const Map<String, String> _tamilNakshatras = <String, String>{
    'Ashwini': 'அசுவினி',
    'Bharani': 'பரணி',
    'Krittika': 'கார்த்திகை',
    'Rohini': 'ரோகிணி',
    'Mrigashira': 'மிருகசீரிடம்',
    'Ardra': 'திருவாதிரை',
    'Punarvasu': 'புனர்பூசம்',
    'Pushya': 'பூசம்',
    'Ashlesha': 'ஆயில்யம்',
    'Magha': 'மகம்',
    'Purva Phalguni': 'பூரம்',
    'Uttara Phalguni': 'உத்திரம்',
    'Hasta': 'ஹஸ்தம்',
    'Chitra': 'சித்திரை',
    'Swati': 'சுவாதி',
    'Vishakha': 'விசாகம்',
    'Anuradha': 'அனுஷம்',
    'Jyeshtha': 'கேட்டை',
    'Mula': 'மூலம்',
    'Purva Ashadha': 'பூராடம்',
    'Uttara Ashadha': 'உத்திராடம்',
    'Shravana': 'திருவோணம்',
    'Dhanishta': 'அவிட்டம்',
    'Shatabhisha': 'சதயம்',
    'Purva Bhadrapada': 'பூரட்டாதி',
    'Uttara Bhadrapada': 'உத்திரட்டாதி',
    'Revati': 'ரேவதி',
  };

  static bool useTamil(bool isEnglish) => !isEnglish;

  static String sign(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilSigns[english] ?? english;
  }

  static String planet(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilPlanets[english] ?? english;
  }

  static String compactPlanet(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return _englishCompactPlanets[english] ?? english;
    }
    return _tamilCompactPlanets[english] ?? english;
  }

  static String nakshatra(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilNakshatras[english] ?? english;
  }

  /// Formats nakshatra with pada for overview / planet rows.
  static String nakshatraWithPada({
    required String englishName,
    int? pada,
    required bool isEnglish,
  }) {
    final name = nakshatra(englishName, isEnglish: isEnglish);
    if (pada == null) {
      return name;
    }
    return isEnglish ? '$name - Pada $pada' : '$name - பாதம் $pada';
  }
}
