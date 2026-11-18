import 'package:alp_engine/alp_engine.dart';

import 'dasha_label_mapper.dart';

/// Formats the active ALP dasha hierarchy for the charts footer strip.
abstract final class AlpDashaDisplayMapper {
  /// Breadcrumb such as `Jupiter-1/Jupiter-1/Ketu-4/...` or Tamil equivalents.
  static String pathValue({
    required AlpTimeWindow window,
    required DateTime eventMoment,
    required bool isEnglish,
    bool isPaid = true,
  }) {
    const dashaEngine = AlpDashaEngine();
    final timeline = dashaEngine.generate(padaWindow: window);
    final lords = AlpDashaPathResolver.activeLordPath(
      timeline: timeline,
      moment: eventMoment,
      padaStartLongitude: window.padaStartLongitude,
      rashiIndex: window.rashiIndex,
    );

    if (lords.isEmpty) {
      return '—';
    }

    var segments = lords
        .map(
          (lord) => DashaLabelMapper.segmentLabel(
            lord: lord,
            useTamil: !isEnglish,
          ),
        )
        .toList();

    if (!isPaid && segments.length > 3) {
      segments = segments.sublist(0, 3);
    }

    return segments.join('/');
  }
}
