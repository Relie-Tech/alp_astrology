import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/calendar_asset_datasource.dart';
import '../../data/repositories/calendar_repository_impl.dart';
import '../../data/services/calendar_lunar_festival_resolver.dart';
import '../../domain/calendar_repository.dart';
import '../../domain/entities/calendar_event.dart';
import '../../../panchangam/presentation/models/panchangam_month_models.dart';

/// Bundled JSON datasource singleton.
final calendarAssetDatasourceProvider = Provider<CalendarAssetDatasource>(
  (ref) => CalendarAssetDatasource(),
);

/// Offline calendar repository.
final calendarRepositoryProvider = Provider<CalendarRepository>(
  (ref) => CalendarRepositoryImpl(ref.watch(calendarAssetDatasourceProvider)),
);

/// Gregorian month key for calendar providers.
@immutable
class CalendarMonthKey {
  const CalendarMonthKey({required this.year, required this.month});

  final int year;
  final int month;

  @override
  bool operator ==(Object other) {
    return other is CalendarMonthKey &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(year, month);
}

/// Asset-backed events for a month (festivals, holidays, muhurtham, ALP).
final calendarMonthProvider =
    FutureProvider.family<List<CalendarEvent>, CalendarMonthKey>(
  (ref, key) async {
    final repository = ref.watch(calendarRepositoryProvider);
    return repository.getEventsByMonth(key.year, key.month);
  },
);

/// Events for a single calendar day from JSON assets.
final calendarDayProvider =
    FutureProvider.family<List<CalendarEvent>, DateTime>(
  (ref, date) async {
    final repository = ref.watch(calendarRepositoryProvider);
    return repository.getEventsByDate(date);
  },
);

/// Next important offline calendar events.
final upcomingEventsProvider = FutureProvider<List<CalendarEvent>>(
  (ref) async {
    final repository = ref.watch(calendarRepositoryProvider);
    return repository.getUpcomingEvents(limit: 10);
  },
);

/// Merges asset events with panchangam-derived lunar festivals.
List<CalendarEvent> mergeMonthCalendarEvents({
  required List<CalendarEvent> assetEvents,
  required PanchangamMonthData month,
}) {
  final lunar = CalendarLunarFestivalResolver.resolve(month);
  final merged = <CalendarEvent>[...assetEvents];
  final seen = merged.map((event) => '${event.dateOnly}|${event.id}').toSet();

  for (final event in lunar) {
    final key = '${event.dateOnly}|${event.id}';
    if (seen.add(key)) {
      merged.add(event);
    }
  }

  merged.sort((a, b) => a.date.compareTo(b.date));
  return merged;
}

List<CalendarEvent> eventsOfType(
  List<CalendarEvent> events,
  CalendarEventType type,
) {
  return events.where((event) => event.type == type).toList(growable: false);
}

Map<DateTime, List<CalendarEvent>> groupEventsByDate(
  List<CalendarEvent> events,
) {
  final grouped = <DateTime, List<CalendarEvent>>{};
  for (final event in events) {
    grouped.putIfAbsent(event.dateOnly, () => []).add(event);
  }
  return grouped;
}
