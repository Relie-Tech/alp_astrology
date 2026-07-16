import '../../domain/entities/calendar_event.dart';
import '../models/calendar_event_json.dart';

/// Maps JSON rows to domain [CalendarEvent] instances.
abstract final class CalendarEventMapper {
  static const defaultYearFrom = 2020;
  static const defaultYearTo = 2050;

  static List<CalendarEvent> expand(CalendarEventJson json) {
    if (json.date != null) {
      final parsed = DateTime.tryParse(json.date!);
      if (parsed == null) {
        return const [];
      }
      return [
        _toDomain(
          json,
          DateTime(parsed.year, parsed.month, parsed.day),
        ),
      ];
    }

    final month = json.month;
    final day = json.day;
    if (month == null || day == null) {
      return const [];
    }

    final fromYear = json.yearFrom ?? defaultYearFrom;
    final toYear = json.yearTo ?? defaultYearTo;
    final events = <CalendarEvent>[];

    for (var year = fromYear; year <= toYear; year++) {
      if (month == 2 && day == 29 && !_isLeapYear(year)) {
        continue;
      }
      events.add(_toDomain(json, DateTime(year, month, day)));
    }

    return events;
  }

  static CalendarEvent _toDomain(CalendarEventJson json, DateTime date) {
    final uniqueId = '${json.id}_${date.year}${date.month}${date.day}';
    return CalendarEvent(
      id: uniqueId,
      date: date,
      titleEnglish: json.title,
      titleTamil: json.titleTa,
      descriptionEnglish: json.description,
      descriptionTamil: json.descriptionTa,
      type: json.type,
    );
  }

  static bool _isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
  }
}
