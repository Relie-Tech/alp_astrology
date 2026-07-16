/// Tamil and English dasha labels for hierarchy display.
class DashaLabelMapper {
  const DashaLabelMapper._();

  static const Map<String, String> _tamilLords = <String, String>{
    'Sun': 'சூரி',
    'Moon': 'சந்',
    'Mars': 'செவ்',
    'Mercury': 'புத',
    'Jupiter': 'குரு',
    'Venus': 'சுக்',
    'Saturn': 'சனி',
    'Rahu': 'ராகு',
    'Ketu': 'கேது',
  };

  /// Fixed display suffix per graha (not Vimshottari sequence order).
  static const Map<String, int> _lordSuffixByLord = <String, int>{
    'Jupiter': 1,
    'Moon': 2,
    'Venus': 2,
    'Sun': 3,
    'Mars': 3,
    'Mercury': 4,
    'Ketu': 4,
    'Rahu': 5,
    'Saturn': 5,
  };

  /// Single graha segment such as `Moon-2` or `சந்-2` (no parent path).
  static String segmentLabel({
    required String lord,
    required bool useTamil,
  }) {
    return _lordSegment(lord, useTamil: useTamil);
  }

  /// Breadcrumb segments for the active dasha path (MD → PR).
  static List<String> currentPathSegments({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required String sookshmaLord,
    required String pranaLord,
    required bool useTamil,
  }) {
    return <String>[
      segmentLabel(lord: mahadashaLord, useTamil: useTamil),
      segmentLabel(lord: antardashaLord, useTamil: useTamil),
      segmentLabel(lord: pratyantardashaLord, useTamil: useTamil),
      segmentLabel(lord: sookshmaLord, useTamil: useTamil),
      segmentLabel(lord: pranaLord, useTamil: useTamil),
    ];
  }

  /// Mahadasha label such as `Jupiter-1` or `குரு-1`.
  static String mahadashaLabel({
    required String lord,
    required bool useTamil,
  }) {
    return _lordSegment(lord, useTamil: useTamil);
  }

  /// Antardasha label such as `Jupiter-1/Moon-2` or `குரு-1/சந்-2`.
  static String antardashaLabel({
    required String mahadashaLord,
    required String antardashaLord,
    required bool useTamil,
  }) {
    return '${_lordSegment(mahadashaLord, useTamil: useTamil)}/'
        '${_lordSegment(antardashaLord, useTamil: useTamil)}';
  }

  /// Pratyantardasha label such as `Jupiter-1/Moon-2/Rahu-5`.
  static String pratyantardashaLabel({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required bool useTamil,
  }) {
    return '${antardashaLabel(
      mahadashaLord: mahadashaLord,
      antardashaLord: antardashaLord,
      useTamil: useTamil,
    )}/${_lordSegment(pratyantardashaLord, useTamil: useTamil)}';
  }

  /// Sookshma label such as `Jupiter-1/Moon-2/Venus-2/Venus-2`.
  static String sookshmadashaLabel({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required String sookshmaLord,
    required bool useTamil,
  }) {
    return '${pratyantardashaLabel(
      mahadashaLord: mahadashaLord,
      antardashaLord: antardashaLord,
      pratyantardashaLord: pratyantardashaLord,
      useTamil: useTamil,
    )}/${_lordSegment(sookshmaLord, useTamil: useTamil)}';
  }

  /// Prana label such as `Jupiter-1/Moon-2/Venus-2/Rahu-5/Jupiter-1`.
  static String pranadashaLabel({
    required String mahadashaLord,
    required String antardashaLord,
    required String pratyantardashaLord,
    required String sookshmaLord,
    required String pranaLord,
    required bool useTamil,
  }) {
    return '${sookshmadashaLabel(
      mahadashaLord: mahadashaLord,
      antardashaLord: antardashaLord,
      pratyantardashaLord: pratyantardashaLord,
      sookshmaLord: sookshmaLord,
      useTamil: useTamil,
    )}/${_lordSegment(pranaLord, useTamil: useTamil)}';
  }

  static String _lordSegment(String lord, {required bool useTamil}) {
    final name = useTamil ? _lordName(lord, useTamil: true) : lord;
    return '$name-${_lordSuffix(lord)}';
  }

  static int _lordSuffix(String lord) {
    return _lordSuffixByLord[lord] ?? 1;
  }

  static String _lordName(String lord, {required bool useTamil}) {
    if (!useTamil) {
      return lord;
    }
    return _tamilLords[lord] ?? lord;
  }
}
