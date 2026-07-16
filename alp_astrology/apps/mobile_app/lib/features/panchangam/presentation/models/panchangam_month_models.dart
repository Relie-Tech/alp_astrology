import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';

import '../mappers/panchangam_month_mapper.dart';
import 'panchangam_place.dart';

/// Cache key for loading an entire Gregorian month.
@immutable
class PanchangamMonthKey {
  const PanchangamMonthKey({
    required this.year,
    required this.month,
    required this.formula,
    required this.sunriseMethod,
    this.place,
  });

  final int year;
  final int month;
  final String formula;
  final String sunriseMethod;
  final PanchangamPlace? place;

  PanchangamPlace get resolvedPlace => place ?? PanchangamPlace.defaultPlace;

  @override
  bool operator ==(Object other) {
    return other is PanchangamMonthKey &&
        other.year == year &&
        other.month == month &&
        other.formula == formula &&
        other.sunriseMethod == sunriseMethod &&
        other.place == place;
  }

  @override
  int get hashCode =>
      Object.hash(year, month, formula, sunriseMethod, place);
}

/// Special day markers for month grid and vrata lists.
enum PanchangamVrataType {
  amavasai,
  pournami,
  ekadashi,
  chaturthi,
  sashti,
  pradosham,
  kiruthigai,
}

/// One calendar cell in the month grid.
class PanchangamMonthDayCell {
  const PanchangamMonthDayCell({
    required this.date,
    required this.result,
  });

  final DateTime date;
  final PanchangamDayResult result;

  Set<PanchangamVrataType> get vrataMarkers =>
      PanchangamMonthMapper.vrataMarkersFor(result);
}

/// Loaded month payload for the calendar UI.
class PanchangamMonthData {
  const PanchangamMonthData({
    required this.year,
    required this.month,
    required this.days,
  });

  final int year;
  final int month;
  final List<PanchangamMonthDayCell> days;

  List<PanchangamMonthDayCell> get vrataDays => days
      .where((cell) => cell.vrataMarkers.isNotEmpty)
      .toList(growable: false);
}

/// Vrata row for the list section.
class PanchangamVrataEntry {
  const PanchangamVrataEntry({
    required this.date,
    required this.type,
    required this.tithiEnglish,
  });

  final DateTime date;
  final PanchangamVrataType type;
  final String tithiEnglish;
}
