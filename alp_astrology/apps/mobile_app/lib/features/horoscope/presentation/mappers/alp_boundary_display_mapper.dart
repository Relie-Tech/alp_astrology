import 'package:alp_engine/alp_engine.dart';
import 'package:intl/intl.dart';

import '../../engine/utils/zodiac_sign.dart';
import 'astrology_display_mapper.dart';

/// UI labels for [AlpTimeWindow] on the horoscope / transit result screen.
abstract final class AlpBoundaryDisplayMapper {
  static final DateFormat _rangeFormat = DateFormat('dd-MMM-yyyy HH:mm:ss');

  /// View model for the minimalist ALP info panel.
  static AlpBoundaryCardModel fromTimeWindow({
    required AlpTimeWindow window,
    required double birthLagnaLongitude,
    required bool isEnglish,
  }) {
    final alpLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: window.birthDateTime,
      moment: window.eventDateTime,
    );
    final nakshatra = NakshatraResolver.resolve(alpLongitude);
    final rashiEnglish = ZodiacSign.names[window.rashiIndex];

    return AlpBoundaryCardModel(
      alpRashiNavLabel: AstrologyDisplayMapper.sign(
        rashiEnglish,
        isEnglish: isEnglish,
      ),
      alpPulliNavLabel: _pulliNavLabel(
        nakshatraEnglish: nakshatra.name,
        nakshatraPada: nakshatra.pada,
        isEnglish: isEnglish,
      ),
      padaSectionTitle: _padaSectionTitle(
        nakshatraEnglish: nakshatra.name,
        nakshatraPada: nakshatra.pada,
        isEnglish: isEnglish,
      ),
      padaRangeLabel: _rangeLabel(window.startTime, window.endTime),
      rashiSectionTitle: _rashiSectionTitle(
        rashiEnglish: rashiEnglish,
        isEnglish: isEnglish,
      ),
      rashiRangeLabel: _rangeLabel(window.rashiStartTime, window.rashiEndTime),
    );
  }

  static String _pulliNavLabel({
    required String nakshatraEnglish,
    required int nakshatraPada,
    required bool isEnglish,
  }) {
    final star = AstrologyDisplayMapper.nakshatra(
      nakshatraEnglish,
      isEnglish: isEnglish,
    );
    return '$star,$nakshatraPada';
  }

  static String _padaSectionTitle({
    required String nakshatraEnglish,
    required int nakshatraPada,
    required bool isEnglish,
  }) {
    final star = AstrologyDisplayMapper.nakshatra(
      nakshatraEnglish,
      isEnglish: isEnglish,
    );
    if (isEnglish) {
      return '$star Star, $nakshatraPada Pada';
    }
    return '$star நட்சத்திரம், $nakshatraPada-ஆம் பாதம்';
  }

  static String _rashiSectionTitle({
    required String rashiEnglish,
    required bool isEnglish,
  }) {
    final sign = AstrologyDisplayMapper.sign(
      rashiEnglish,
      isEnglish: isEnglish,
    );
    if (isEnglish) {
      return '$sign Sign';
    }
    return '$sign ராசி';
  }

  static String _rangeLabel(DateTime start, DateTime end) {
    final from = _rangeFormat.format(start).toUpperCase();
    final to = _rangeFormat.format(end).toUpperCase();
    return '$from to $to';
  }
}

/// Immutable presentation model for [HoroscopeAlpInfoPanel].
class AlpBoundaryCardModel {
  const AlpBoundaryCardModel({
    required this.alpRashiNavLabel,
    required this.alpPulliNavLabel,
    required this.padaSectionTitle,
    required this.padaRangeLabel,
    required this.rashiSectionTitle,
    required this.rashiRangeLabel,
  });

  final String alpRashiNavLabel;
  final String alpPulliNavLabel;
  final String padaSectionTitle;
  final String padaRangeLabel;
  final String rashiSectionTitle;
  final String rashiRangeLabel;

  @Deprecated('Use padaSectionTitle')
  String get activePadaTitle => padaSectionTitle;

  @Deprecated('Use rashiSectionTitle')
  String get activeRashiTitle => rashiSectionTitle;
}
