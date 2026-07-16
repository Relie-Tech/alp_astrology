import 'package:flutter/material.dart';

import '../../domain/entities/calendar_event.dart';

/// Color codes for offline calendar event types.
abstract final class CalendarEventColors {
  static const Color festival = Color(0xFFC62828);
  static const Color holiday = Color(0xFF1565C0);
  static const Color muhurtham = Color(0xFF2E7D32);
  static const Color alpSpecial = Color(0xFFE65100);

  static Color forType(CalendarEventType type) {
    return switch (type) {
      CalendarEventType.festival => festival,
      CalendarEventType.holiday => holiday,
      CalendarEventType.muhurtham => muhurtham,
      CalendarEventType.alpSpecial => alpSpecial,
    };
  }

  static Color cellBackground({
    required bool hasFestival,
    required bool hasHoliday,
    required bool hasMuhurtham,
  }) {
    if (hasFestival) {
      return festival.withValues(alpha: 0.14);
    }
    if (hasHoliday) {
      return holiday.withValues(alpha: 0.14);
    }
    if (hasMuhurtham) {
      return muhurtham.withValues(alpha: 0.12);
    }
    return Colors.transparent;
  }

  static IconData iconFor(CalendarEventType type) {
    return switch (type) {
      CalendarEventType.festival => Icons.celebration_outlined,
      CalendarEventType.holiday => Icons.flag_outlined,
      CalendarEventType.muhurtham => Icons.diamond_rounded,
      CalendarEventType.alpSpecial => Icons.auto_awesome_outlined,
    };
  }
}
