import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import 'astrology_display_mapper.dart';
import 'dasha_label_mapper.dart';

/// Builds Hora / Dasha footer strings under the rasi chart (desktop layout).
abstract final class ChartMetaFooterMapper {
  /// Hora lord and current Vimshottari dasha path (same labels as [DashaHierarchyTab]).
  static ({String hora, String dasha}) horaDashaValues({
    required HoroscopeResult result,
    required bool isEnglish,
    String? horaLord,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
  }) {
    final horaLabel = horaLord == null
        ? '—'
        : AstrologyDisplayMapper.compactPlanet(
            horaLord,
            isEnglish: isEnglish,
          );
    return (
      hora: horaLabel,
      dasha: vimshottariDashaPathValue(
            result: result,
            isEnglish: isEnglish,
          ) ??
          '—',
    );
  }

  /// Legacy line format — hora + dasha rows.
  static List<String> horaDashaLines({
    required HoroscopeResult result,
    required bool isEnglish,
    String? horaLord,
    BirthDetails? birthDetails,
    DateTime? eventMoment,
  }) {
    final horaLabel = horaLord == null ? '—' : horaLord;
    final dashaValues = vimshottariDashaPathValue(
      result: result,
      isEnglish: isEnglish,
    );
    return <String>[
      'Hora: $horaLabel',
      'Dasha:',
      dashaValues ?? '—',
    ];
  }

  /// Matches [DashaHeroCard] / தசா tab breadcrumb exactly.
  static String? vimshottariDashaPathValue({
    required HoroscopeResult result,
    required bool isEnglish,
  }) {
    final dasha = result.dashaResult;
    final segments = DashaLabelMapper.currentPathSegments(
      mahadashaLord: dasha.currentMahadasha.lord,
      antardashaLord: dasha.currentAntardasha.lord,
      pratyantardashaLord: dasha.currentPratyantardasha.lord,
      sookshmaLord: dasha.currentSookshmadasha.lord,
      pranaLord: dasha.currentPranadasha.lord,
      useTamil: !isEnglish,
    );

    return segments.isEmpty ? null : segments.join('/');
  }
}
