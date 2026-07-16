import 'entities/calendar_event.dart';

/// Offline calendar event repository contract.
abstract class CalendarRepository {
  /// Loads and indexes bundled JSON assets (idempotent).
  Future<void> ensureLoaded();

  /// All events on [date] (calendar day, time ignored).
  Future<List<CalendarEvent>> getEventsByDate(DateTime date);

  /// All events in the Gregorian month.
  Future<List<CalendarEvent>> getEventsByMonth(int year, int month);

  /// Next [limit] events on or after [from] (defaults to today).
  Future<List<CalendarEvent>> getUpcomingEvents({
    DateTime? from,
    int limit = 10,
  });
}
