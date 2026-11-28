/// Astrological data profile extracted for ALP ASTRA AI prediction generation.
class AlpAstraProfile {
  const AlpAstraProfile({
    required this.clientName,
    required this.gender,
    required this.birthDateTime,
    required this.birthPlace,
    required this.eventDateTime,
    required this.currentAgeYears,
    required this.currentAgeMonths,
    required this.janmaLagnaRasi,
    required this.janmaLagnaNakshatra,
    required this.janmaLagnaPada,
    required this.janmaLagnaLord,
    required this.janmaRasi,
    required this.janmaNakshatra,
    required this.janmaPada,
    required this.alpLagnaRasi,
    required this.alpLagnaDegreeInSign,
    required this.alpLagnaNakshatra,
    required this.alpLagnaPada,
    required this.alpLagnaLord,
    required this.alpLagnaSubLord,
    required this.currentMahadasha,
    required this.currentAntardasha,
    required this.grahaPlacements,
  });

  /// Name of the native.
  final String clientName;

  /// Gender ('ஆண்' / 'பெண்' / 'Male' / 'Female').
  final String gender;

  /// Birth date and time.
  final DateTime birthDateTime;

  /// Birth location / city.
  final String birthPlace;

  /// Moment for which prediction is calculated (usually now).
  final DateTime eventDateTime;

  /// Native's age in full years at [eventDateTime].
  final int currentAgeYears;

  /// Native's age remaining months.
  final int currentAgeMonths;

  /// Janma Lagna Rasi name (e.g. 'ரிஷபம்' / 'Taurus').
  final String janmaLagnaRasi;

  /// Janma Lagna Nakshatra (e.g. 'கார்த்திகை').
  final String janmaLagnaNakshatra;

  /// Janma Lagna Pada (1–4).
  final int janmaLagnaPada;

  /// Janma Lagna Lord (e.g. 'சுக்கிரன்').
  final String janmaLagnaLord;

  /// Janma Moon Rasi (e.g. 'மிதுனம்').
  final String janmaRasi;

  /// Janma Moon Nakshatra (e.g. 'திருவாதிரை').
  final String janmaNakshatra;

  /// Janma Moon Pada (1–4).
  final int janmaPada;

  /// Active progressed ALP Lagna Rasi (e.g. 'சிம்மம்').
  final String alpLagnaRasi;

  /// Degree within ALP sign (0.0° to 30.0°).
  final double alpLagnaDegreeInSign;

  /// Active ALP Lagna Nakshatra (e.g. 'உத்திரம்').
  final String alpLagnaNakshatra;

  /// Active ALP Lagna Pada (1–4).
  final int alpLagnaPada;

  /// Active ALP Lagna Sign Lord (e.g. 'சூரியன்').
  final String alpLagnaLord;

  /// Active ALP Lagna Sub-Lord (e.g. 'சூரியன்' / 'சுக்').
  final String alpLagnaSubLord;

  /// Active Mahadasha Lord.
  final String currentMahadasha;

  /// Active Antardasha (Bhukti) Lord.
  final String currentAntardasha;

  /// Graha placements relative to Janma Lagna and active ALP Lagna.
  final List<AlpAstraGrahaPlacement> grahaPlacements;
}

/// Placement of a single Graha relative to both Janma and ALP Lagna.
class AlpAstraGrahaPlacement {
  const AlpAstraGrahaPlacement({
    required this.grahaName,
    required this.rasiName,
    required this.houseFromJanma,
    required this.houseFromAlp,
    this.isRetrograde = false,
  });

  /// Name of the planet (சூரியன், சந்திரன், செவ்வாய், புதன், குரு, சுக்கிரன், சனி, ராகு, கேது).
  final String grahaName;

  /// Rasi name where the planet sits in the natal chart.
  final String rasiName;

  /// House number from Janma Lagna (1 to 12).
  final int houseFromJanma;

  /// House number from active ALP Lagna (1 to 12).
  final int houseFromAlp;

  /// Whether the planet is retrograde (வக்ரம்).
  final bool isRetrograde;
}
