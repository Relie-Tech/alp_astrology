import 'package:alp_engine/alp_engine.dart';

import '../models/panchangam_month_models.dart';
import 'panchangam_display_mapper.dart';

/// Month calendar helpers — vrata detection and labels.
abstract final class PanchangamMonthMapper {
  static Set<PanchangamVrataType> vrataMarkersFor(PanchangamDayResult result) {
    final tithi = result.tithi.primary;
    final markers = <PanchangamVrataType>{};

    if (tithi == 'Shukla Purnima' || tithi == 'Purnima') {
      markers.add(PanchangamVrataType.pournami);
    } else if (tithi == 'Krishna Purnima' || tithi == 'Amavasya') {
      markers.add(PanchangamVrataType.amavasai);
    }

    if (tithi.contains('Ekadashi')) {
      markers.add(PanchangamVrataType.ekadashi);
    }
    if (tithi.contains('Chaturthi')) {
      markers.add(PanchangamVrataType.chaturthi);
    }
    if (tithi.contains('Shashthi')) {
      markers.add(PanchangamVrataType.sashti);
    }
    if (tithi.contains('Trayodashi')) {
      markers.add(PanchangamVrataType.pradosham);
    }

    final nakshatra = result.nakshatra.primary;
    if (nakshatra == 'Krittika') {
      markers.add(PanchangamVrataType.kiruthigai);
    }

    return markers;
  }

  static String vrataLabel(
    PanchangamVrataType type, {
    required bool isEnglish,
  }) {
    if (isEnglish) {
      return switch (type) {
        PanchangamVrataType.amavasai => 'Amavasai',
        PanchangamVrataType.pournami => 'Pournami',
        PanchangamVrataType.ekadashi => 'Ekadashi',
        PanchangamVrataType.chaturthi => 'Chaturthi',
        PanchangamVrataType.sashti => 'Sashti',
        PanchangamVrataType.pradosham => 'Pradosham',
        PanchangamVrataType.kiruthigai => 'Kiruthigai',
      };
    }
    return switch (type) {
      PanchangamVrataType.amavasai => 'அமாவாசை',
      PanchangamVrataType.pournami => 'பௌர்ணமி',
      PanchangamVrataType.ekadashi => 'ஏகாதசி',
      PanchangamVrataType.chaturthi => 'சதுர்த்தி',
      PanchangamVrataType.sashti => 'சஷ்டி',
      PanchangamVrataType.pradosham => 'பிரதோஷம்',
      PanchangamVrataType.kiruthigai => 'கிருத்திகை',
    };
  }

  static String tamilMonthRange({
    required List<PanchangamMonthDayCell> days,
    required bool isEnglish,
  }) {
    if (days.isEmpty) {
      return '';
    }

    final first = PanchangamDisplayMapper.tamilMonth(
      days.first.result.tamilMonth.primary,
      isEnglish: isEnglish,
    );
    final last = PanchangamDisplayMapper.tamilMonth(
      days.last.result.tamilMonth.primary,
      isEnglish: isEnglish,
    );

    if (first == last) {
      return first;
    }
    return '$first – $last';
  }

  static List<PanchangamVrataEntry> vrataEntries(
    PanchangamMonthData month, {
    required bool isEnglish,
  }) {
    final entries = <PanchangamVrataEntry>[];
    for (final cell in month.vrataDays) {
      for (final type in cell.vrataMarkers) {
        entries.add(
          PanchangamVrataEntry(
            date: cell.date,
            type: type,
            tithiEnglish: cell.result.tithi.primary,
          ),
        );
      }
    }
    entries.sort((a, b) => a.date.compareTo(b.date));
    return entries;
  }
}
