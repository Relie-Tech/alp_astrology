import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../horoscope/domain/entities/horoscope_result.dart';
import '../../../horoscope/presentation/providers/engine_provider.dart';
import '../mappers/panchangam_transit_mapper.dart';

/// Normalizes [date] to midnight for stable provider cache keys.
DateTime panchangamKundaliDateKey(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

/// Daily transit horoscope for the Panchangam Kundali tab.
final panchangamKundaliProvider =
    FutureProvider.family<HoroscopeResult, DateTime>((ref, date) {
  final key = panchangamKundaliDateKey(date);
  return ref.read(calculationPipelineProvider).execute(
        PanchangamTransitMapper.birthDetailsForDate(key),
      );
});
