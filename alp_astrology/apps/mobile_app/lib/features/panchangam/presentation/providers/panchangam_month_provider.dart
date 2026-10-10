import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/panchangam_month_models.dart';
import 'panchangam_day_provider.dart';
import 'panchangam_hora_provider.dart';

/// Full Panchangam data for every day in a Gregorian month.
final panchangamMonthProvider =
    FutureProvider.family<PanchangamMonthData, PanchangamMonthKey>(
  (ref, key) async {
    final lastDay = DateTime(key.year, key.month + 1, 0).day;
    final cells = <PanchangamMonthDayCell>[];

    for (var day = 1; day <= lastDay; day++) {
      await Future.delayed(Duration.zero);
      final date = DateTime(key.year, key.month, day);
      final timingsKey = PanchangamTimingsKey(
        date: date,
        formula: key.formula,
        sunriseMethod: key.sunriseMethod,
        place: key.place,
      );
      final result = await ref.read(panchangamDayProvider(timingsKey).future);
      cells.add(PanchangamMonthDayCell(date: date, result: result));
    }

    return PanchangamMonthData(
      year: key.year,
      month: key.month,
      days: cells,
    );
  },
);

PanchangamMonthKey panchangamMonthKey({
  required DateTime month,
  required String formula,
  required String sunriseMethod,
}) {
  return PanchangamMonthKey(
    year: month.year,
    month: month.month,
    formula: formula,
    sunriseMethod: sunriseMethod,
  );
}
