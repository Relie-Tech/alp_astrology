import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../domain/entities/calendar_event.dart';
import '../theme/calendar_event_colors.dart';

/// Bottom sheet listing all calendar events for a selected day.
class CalendarDayEventsSheet extends StatelessWidget {
  const CalendarDayEventsSheet({
    required this.date,
    required this.events,
    required this.isEnglish,
    required this.onOpenDayView,
    super.key,
  });

  final DateTime date;
  final List<CalendarEvent> events;
  final bool isEnglish;
  final VoidCallback onOpenDayView;

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    required List<CalendarEvent> events,
    required bool isEnglish,
    required VoidCallback onOpenDayView,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CalendarDayEventsSheet(
        date: date,
        events: events,
        isEnglish: isEnglish,
        onOpenDayView: onOpenDayView,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = isEnglish ? 'en' : 'ta';
    final header = DateFormat('dd-MMM-yyyy, EEEE', locale).format(date);
    final grouped = <CalendarEventType, List<CalendarEvent>>{};
    for (final event in events) {
      grouped.putIfAbsent(event.type, () => []).add(event);
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              header,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (events.isEmpty)
              Text(
                isEnglish ? 'No calendar events' : 'நாள்காட்டி நிகழ்வுகள் இல்லை',
                style: GoogleFonts.inter(color: AlpBrandColors.textSecondary),
              )
            else ...[
              for (final type in CalendarEventType.values)
                if (grouped[type]?.isNotEmpty ?? false) ...[
                  _TypeHeader(type: type, isEnglish: isEnglish),
                  const SizedBox(height: 6),
                  for (final event in grouped[type]!)
                    _EventLine(event: event, isEnglish: isEnglish),
                  const SizedBox(height: 10),
                ],
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                onOpenDayView();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AlpBrandColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
                ),
              ),
              child: Text(
                isEnglish ? 'Open Day Panchangam' : 'நாள் பஞ்சாங்கம் பார்',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeHeader extends StatelessWidget {
  const _TypeHeader({required this.type, required this.isEnglish});

  final CalendarEventType type;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      CalendarEventType.festival =>
        isEnglish ? 'Festivals' : 'பண்டிகை',
      CalendarEventType.holiday =>
        isEnglish ? 'Holidays' : 'விடுமுறை',
      CalendarEventType.muhurtham =>
        isEnglish ? 'Muhurtha' : 'முஹூர்த்தம்',
      CalendarEventType.alpSpecial =>
        isEnglish ? 'ALP Special' : 'ALP சிறப்பு',
    };

    return Row(
      children: [
        Icon(
          CalendarEventColors.iconFor(type),
          size: 16,
          color: CalendarEventColors.forType(type),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: CalendarEventColors.forType(type),
          ),
        ),
      ],
    );
  }
}

class _EventLine extends StatelessWidget {
  const _EventLine({required this.event, required this.isEnglish});

  final CalendarEvent event;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 22, bottom: 4),
      child: Text(
        '• ${event.title(isEnglish: isEnglish)}',
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AlpBrandColors.textPrimary,
        ),
      ),
    );
  }
}
