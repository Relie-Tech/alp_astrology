import 'package:flutter/foundation.dart';

/// Offline calendar event categories.
enum CalendarEventType {
  festival,
  holiday,
  muhurtham,
  alpSpecial,
}

/// Single offline calendar event loaded from bundled JSON assets.
@immutable
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.date,
    required this.titleEnglish,
    required this.titleTamil,
    required this.descriptionEnglish,
    required this.descriptionTamil,
    required this.type,
  });

  final String id;
  final DateTime date;
  final String titleEnglish;
  final String titleTamil;
  final String descriptionEnglish;
  final String descriptionTamil;
  final CalendarEventType type;

  DateTime get dateOnly =>
      DateTime(date.year, date.month, date.day);

  String title({required bool isEnglish}) =>
      isEnglish ? titleEnglish : titleTamil;

  String description({required bool isEnglish}) =>
      isEnglish ? descriptionEnglish : descriptionTamil;

  @override
  bool operator ==(Object other) {
    return other is CalendarEvent &&
        other.id == id &&
        other.dateOnly == dateOnly &&
        other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, dateOnly, type);
}
