import '../../domain/calendar_repository.dart';
import '../../domain/entities/calendar_event.dart';
import '../datasources/calendar_asset_datasource.dart';

/// Offline JSON-backed [CalendarRepository].
class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl(this._datasource);

  final CalendarAssetDatasource _datasource;
  List<CalendarEvent>? _events;

  @override
  Future<void> ensureLoaded() async {
    _events ??= await _datasource.loadAll();
  }

  @override
  Future<List<CalendarEvent>> getEventsByDate(DateTime date) async {
    await ensureLoaded();
    final key = DateTime(date.year, date.month, date.day);
    return _events!
        .where((event) => event.dateOnly == key)
        .toList(growable: false);
  }

  @override
  Future<List<CalendarEvent>> getEventsByMonth(int year, int month) async {
    await ensureLoaded();
    return _events!
        .where((event) => event.date.year == year && event.date.month == month)
        .toList(growable: false);
  }

  @override
  Future<List<CalendarEvent>> getUpcomingEvents({
    DateTime? from,
    int limit = 10,
  }) async {
    await ensureLoaded();
    final start = from ?? DateTime.now();
    final startDay = DateTime(start.year, start.month, start.day);

    return _events!
        .where((event) => !event.dateOnly.isBefore(startDay))
        .take(limit)
        .toList(growable: false);
  }
}
