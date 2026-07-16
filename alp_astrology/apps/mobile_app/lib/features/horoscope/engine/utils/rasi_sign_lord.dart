/// Parashara rasi (sign) lords used for Rule charts and adhipathi lookup.
abstract final class RasiSignLord {
  static const Map<String, String> _lordBySign = <String, String>{
    'Mesha': 'Mars',
    'Vrishabha': 'Venus',
    'Mithuna': 'Mercury',
    'Karka': 'Moon',
    'Simha': 'Sun',
    'Kanya': 'Mercury',
    'Tula': 'Venus',
    'Vrischika': 'Mars',
    'Dhanu': 'Jupiter',
    'Makara': 'Saturn',
    'Kumbha': 'Saturn',
    'Meena': 'Jupiter',
  };

  /// Planet name that owns [signName] (Mesha → Mars, …).
  static String? planetForSign(String signName) {
    return _lordBySign[signName];
  }

  /// All signs ruled by [planetName] (Mars → Mesha, Vrischika, …).
  static Set<String> signsForPlanet(String planetName) {
    return {
      for (final entry in _lordBySign.entries)
        if (entry.value == planetName) entry.key,
    };
  }
}
