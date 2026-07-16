/// Sidereal zodiac sign helpers.
class ZodiacSign {
  const ZodiacSign._();

  static const List<String> names = <String>[
    'Mesha',
    'Vrishabha',
    'Mithuna',
    'Karka',
    'Simha',
    'Kanya',
    'Tula',
    'Vrischika',
    'Dhanu',
    'Makara',
    'Kumbha',
    'Meena',
  ];

  /// Standard sidereal rashi glyphs (Mesha → Meena).
  static const List<String> symbols = <String>[
    '♈',
    '♉',
    '♊',
    '♋',
    '♌',
    '♍',
    '♎',
    '♏',
    '♐',
    '♑',
    '♒',
    '♓',
  ];

  /// Sign name for a sidereal longitude in degrees.
  static String nameForLongitude(double longitude) {
    final index = (longitude % 360 / 30).floor() % names.length;
    return names[index];
  }

  /// Rashi glyph for [signName].
  static String symbolForName(String signName) {
    final index = names.indexOf(signName);
    if (index < 0) {
      return '↑';
    }
    return symbols[index];
  }

  /// Degree within sign for a sidereal longitude in degrees.
  static double degreeInSign(double longitude) {
    return longitude % 30;
  }

  /// Zero-based sign index for [signName].
  static int indexForName(String signName) {
    final index = names.indexOf(signName);
    if (index < 0) {
      throw ArgumentError.value(signName, 'signName', 'Unknown zodiac sign.');
    }
    return index;
  }

  /// Sign name at [offset] houses from [startIndex].
  static String signAtOffset(int startIndex, int offset) {
    return names[(startIndex + offset) % names.length];
  }
}
