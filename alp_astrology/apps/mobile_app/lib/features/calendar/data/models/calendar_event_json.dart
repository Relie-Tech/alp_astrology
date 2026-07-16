import '../../domain/entities/calendar_event.dart';

/// Raw JSON row from bundled calendar assets.
class CalendarEventJson {
  const CalendarEventJson({
    required this.id,
    required this.title,
    required this.titleTa,
    required this.description,
    required this.descriptionTa,
    required this.type,
    this.date,
    this.month,
    this.day,
    this.yearFrom,
    this.yearTo,
  });

  final String id;
  final String? date;
  final int? month;
  final int? day;
  final int? yearFrom;
  final int? yearTo;
  final String title;
  final String titleTa;
  final String description;
  final String descriptionTa;
  final CalendarEventType type;

  factory CalendarEventJson.fromJson(Map<String, dynamic> json) {
    return CalendarEventJson(
      id: json['id'] as String,
      date: json['date'] as String?,
      month: json['month'] as int?,
      day: json['day'] as int?,
      yearFrom: json['yearFrom'] as int?,
      yearTo: json['yearTo'] as int?,
      title: json['title'] as String,
      titleTa: json['titleTa'] as String? ?? json['title'] as String,
      description: json['description'] as String? ?? '',
      descriptionTa: json['descriptionTa'] as String? ?? json['description'] as String? ?? '',
      type: _parseType(json['type'] as String),
    );
  }

  static CalendarEventType _parseType(String raw) {
    return switch (raw) {
      'festival' => CalendarEventType.festival,
      'holiday' => CalendarEventType.holiday,
      'muhurtham' => CalendarEventType.muhurtham,
      'alpSpecial' => CalendarEventType.alpSpecial,
      _ => CalendarEventType.festival,
    };
  }
}
