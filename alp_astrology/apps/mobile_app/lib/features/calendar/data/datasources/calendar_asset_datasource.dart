import 'dart:convert';

import 'package:flutter/services.dart';

import '../mappers/calendar_event_mapper.dart';
import '../models/calendar_event_json.dart';
import '../../domain/entities/calendar_event.dart';

/// Loads calendar events from bundled JSON assets.
class CalendarAssetDatasource {
  static const festivalsAsset = 'assets/data/calendar/festivals_tn.json';
  static const holidaysAsset = 'assets/data/calendar/holidays_india.json';
  static const muhurthamAsset = 'assets/data/calendar/muhurtham_days.json';

  List<CalendarEvent>? _cache;

  Future<List<CalendarEvent>> loadAll() async {
    if (_cache != null) {
      return _cache!;
    }

    final festivals = await _loadFile(festivalsAsset);
    final holidays = await _loadFile(holidaysAsset);
    final muhurtham = await _loadFile(muhurthamAsset);

    final merged = <CalendarEvent>[
      ...festivals,
      ...holidays,
      ...muhurtham,
    ]..sort((a, b) => a.date.compareTo(b.date));

    _cache = merged;
    return merged;
  }

  Future<List<CalendarEvent>> _loadFile(String path) async {
    final raw = await rootBundle.loadString(path);
    final decoded = jsonDecode(raw) as List<dynamic>;
    final events = <CalendarEvent>[];

    for (final item in decoded) {
      final json = CalendarEventJson.fromJson(item as Map<String, dynamic>);
      events.addAll(CalendarEventMapper.expand(json));
    }

    return events;
  }
}
