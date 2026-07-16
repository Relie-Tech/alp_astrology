import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../calendar/domain/entities/calendar_event.dart';
import '../../../../calendar/presentation/providers/calendar_providers.dart';
import '../../../../calendar/presentation/theme/calendar_event_colors.dart';
import '../../../../calendar/presentation/widgets/calendar_day_events_sheet.dart';
import '../../../../calendar/presentation/widgets/upcoming_events_section.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../mappers/panchangam_month_mapper.dart';
import '../../models/panchangam_month_models.dart';
import '../../providers/panchangam_month_provider.dart';
import '../panchangam_month_navigator.dart';
import '../panchangam_skeleton.dart';

/// Stateful month calendar with navigation, grid, festivals, and vrata lists.
class PanchangamMonthView extends ConsumerStatefulWidget {
  const PanchangamMonthView({
    required this.focusedMonth,
    required this.isEnglish,
    required this.onDateSelected,
    required this.onMonthChanged,
    super.key,
  });

  final DateTime focusedMonth;
  final bool isEnglish;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  ConsumerState<PanchangamMonthView> createState() =>
      _PanchangamMonthViewState();
}

class _PanchangamMonthViewState extends ConsumerState<PanchangamMonthView> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: sunriseMethodNotifier,
      builder: (context, sunriseMethod, _) {
        return ValueListenableBuilder<String>(
          valueListenable: horaFormulaNotifier,
          builder: (context, formula, __) {
            final monthKey = panchangamMonthKey(
              month: widget.focusedMonth,
              formula: formula,
              sunriseMethod: sunriseMethod,
            );
            final monthAsync = ref.watch(panchangamMonthProvider(monthKey));

            final tamilLine = monthAsync.maybeWhen(
              data: (month) => PanchangamMonthMapper.tamilMonthRange(
                days: month.days,
                isEnglish: widget.isEnglish,
              ),
              orElse: () => null,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PanchangamMonthNavigator(
                  focusedMonth: widget.focusedMonth,
                  isEnglish: widget.isEnglish,
                  tamilMonthLine: tamilLine,
                  loading: monthAsync.isLoading,
                  onPreviousMonth: () {
                    final prev = DateTime(
                      widget.focusedMonth.year,
                      widget.focusedMonth.month - 1,
                    );
                    widget.onMonthChanged(prev);
                  },
                  onNextMonth: () {
                    final next = DateTime(
                      widget.focusedMonth.year,
                      widget.focusedMonth.month + 1,
                    );
                    widget.onMonthChanged(next);
                  },
                  onJumpToToday: () {
                    final now = DateTime.now();
                    widget.onMonthChanged(DateTime(now.year, now.month));
                  },
                ),
                Expanded(
                  child: monthAsync.when(
                    loading: () => const _MonthLoadingState(),
                    error: (error, _) => _MonthErrorState(
                      isEnglish: widget.isEnglish,
                      message: error.toString(),
                    ),
                    data: (month) => _MonthContent(
                      month: month,
                      isEnglish: widget.isEnglish,
                      onDateSelected: widget.onDateSelected,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MonthLoadingState extends StatelessWidget {
  const _MonthLoadingState();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        0,
        AlpFormLayout.pageH,
        24,
      ),
      child: PanchangamMonthSkeleton(),
    );
  }
}

class _MonthErrorState extends StatelessWidget {
  const _MonthErrorState({
    required this.isEnglish,
    required this.message,
  });

  final bool isEnglish;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isEnglish
              ? 'Unable to load month calendar:\n$message'
              : 'மாத காலண்டர் ஏற்ற முடியவில்லை:\n$message',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AlpBrandColors.textSecondary),
        ),
      ),
    );
  }
}

class _MonthContent extends ConsumerWidget {
  const _MonthContent({
    required this.month,
    required this.isEnglish,
    required this.onDateSelected,
  });

  final PanchangamMonthData month;
  final bool isEnglish;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarKey = CalendarMonthKey(year: month.year, month: month.month);
    final calendarAsync = ref.watch(calendarMonthProvider(calendarKey));

    return calendarAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => _MonthEventsBody(
        month: month,
        events: mergeMonthCalendarEvents(assetEvents: const [], month: month),
        isEnglish: isEnglish,
        onDateSelected: onDateSelected,
      ),
      data: (assetEvents) {
        final events = mergeMonthCalendarEvents(
          assetEvents: assetEvents,
          month: month,
        );
        return _MonthEventsBody(
          month: month,
          events: events,
          isEnglish: isEnglish,
          onDateSelected: onDateSelected,
        );
      },
    );
  }
}

class _MonthEventsBody extends StatelessWidget {
  const _MonthEventsBody({
    required this.month,
    required this.events,
    required this.isEnglish,
    required this.onDateSelected,
  });

  final PanchangamMonthData month;
  final List<CalendarEvent> events;
  final bool isEnglish;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final vrataEntries = PanchangamMonthMapper.vrataEntries(
      month,
      isEnglish: isEnglish,
    );
    final festivals = eventsOfType(events, CalendarEventType.festival);
    final holidays = eventsOfType(events, CalendarEventType.holiday);
    final muhurtham = eventsOfType(events, CalendarEventType.muhurtham);

    final festivalDays = {for (final e in festivals) e.date.day};
    final holidayDays = {for (final e in holidays) e.date.day};
    final muhurthaDays = {for (final e in muhurtham) e.date.day};

    final festivalsByDate = groupEventsByDate(festivals);
    final holidaysByDate = groupEventsByDate(holidays);
    final muhurthamByDate = groupEventsByDate(muhurtham);

    void openDate(DateTime date) {
      final dayEvents = events
          .where(
            (event) =>
                event.date.year == date.year &&
                event.date.month == date.month &&
                event.date.day == date.day,
          )
          .toList(growable: false);
      CalendarDayEventsSheet.show(
        context,
        date: date,
        events: dayEvents,
        isEnglish: isEnglish,
        onOpenDayView: () => onDateSelected(date),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        0,
        AlpFormLayout.pageH,
        24,
      ),
      children: [
        _MonthGridCard(
          month: month,
          festivalDays: festivalDays,
          holidayDays: holidayDays,
          muhurthaDays: muhurthaDays,
          isEnglish: isEnglish,
          onDateSelected: openDate,
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: isEnglish ? 'Festivals (Pandigai)' : 'பண்டிகை நாட்கள்',
          child: festivalsByDate.isEmpty
              ? _EmptyLine(
                  isEnglish
                      ? 'No festivals this month'
                      : 'இந்த மாதம் பண்டிகை இல்லை',
                )
              : Column(
                  children: [
                    for (final entry in festivalsByDate.entries.toList()
                      ..sort((a, b) => a.key.compareTo(b.key)))
                      _CalendarEventGroupRow(
                        date: entry.key,
                        entries: entry.value,
                        type: CalendarEventType.festival,
                        isEnglish: isEnglish,
                        onTap: () => openDate(entry.key),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: isEnglish ? 'Government Holidays' : 'விடுமுறை நாட்கள்',
          child: holidaysByDate.isEmpty
              ? _EmptyLine(
                  isEnglish
                      ? 'No holidays this month'
                      : 'இந்த மாதம் விடுமுறை இல்லை',
                )
              : Column(
                  children: [
                    for (final entry in holidaysByDate.entries.toList()
                      ..sort((a, b) => a.key.compareTo(b.key)))
                      _CalendarEventGroupRow(
                        date: entry.key,
                        entries: entry.value,
                        type: CalendarEventType.holiday,
                        isEnglish: isEnglish,
                        onTap: () => openDate(entry.key),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: isEnglish ? 'Subha Muhurtha Days' : 'சுப முஹூர்த்த நாட்கள்',
          child: muhurthamByDate.isEmpty
              ? _EmptyLine(
                  isEnglish
                      ? 'No muhurtha days this month'
                      : 'இந்த மாதம் முஹூர்த்த நாட்கள் இல்லை',
                )
              : Column(
                  children: [
                    for (final entry in muhurthamByDate.entries.toList()
                      ..sort((a, b) => a.key.compareTo(b.key)))
                      _CalendarEventGroupRow(
                        date: entry.key,
                        entries: entry.value,
                        type: CalendarEventType.muhurtham,
                        isEnglish: isEnglish,
                        onTap: () => openDate(entry.key),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        _SectionCard(
          title: isEnglish
              ? 'Important Vrata Days'
              : 'முக்கிய விரத நாட்கள்',
          child: vrataEntries.isEmpty
              ? _EmptyLine(
                  isEnglish
                      ? 'No vrata days detected'
                      : 'விரத நாட்கள் இல்லை',
                )
              : Column(
                  children: [
                    for (final entry in vrataEntries)
                      _VrataRow(
                        entry: entry,
                        isEnglish: isEnglish,
                        onTap: () => onDateSelected(entry.date),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        UpcomingEventsSection(
          isEnglish: isEnglish,
          onEventTap: (event) => openDate(event.date),
        ),
      ],
    );
  }
}

class _MonthGridCard extends StatelessWidget {
  const _MonthGridCard({
    required this.month,
    required this.festivalDays,
    required this.holidayDays,
    required this.muhurthaDays,
    required this.isEnglish,
    required this.onDateSelected,
  });

  final PanchangamMonthData month;
  final Set<int> festivalDays;
  final Set<int> holidayDays;
  final Set<int> muhurthaDays;
  final bool isEnglish;
  final ValueChanged<DateTime> onDateSelected;

  static const _weekdaysEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _weekdaysTa = ['ஞா', 'தி', 'செ', 'பு', 'வி', 'வெ', 'ச'];

  @override
  Widget build(BuildContext context) {
    final firstWeekday =
        DateTime(month.year, month.month, 1).weekday % 7; // Sun=0
    final daysInMonth = month.days.length;
    final now = DateTime.now();
    final weekdays = isEnglish ? _weekdaysEn : _weekdaysTa;

    final cellsByDay = {
      for (final cell in month.days) cell.date.day: cell,
    };

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: AlpBrandColors.homeGoldGradient,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Center(
                          child: Text(
                            weekdays[i],
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: i == 0
                                  ? const Color(0xFFC62828)
                                  : AlpBrandColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: firstWeekday + daysInMonth,
                  itemBuilder: (context, index) {
                    if (index < firstWeekday) {
                      return const SizedBox.shrink();
                    }
                    final day = index - firstWeekday + 1;
                    final date = DateTime(month.year, month.month, day);
                    final cell = cellsByDay[day];
                    final isToday = date.year == now.year &&
                        date.month == now.month &&
                        date.day == now.day;
                    final isSunday = date.weekday == DateTime.sunday;
                    final isFestival = festivalDays.contains(day);
                    final isHoliday = holidayDays.contains(day);
                    final isMuhurtha = muhurthaDays.contains(day);

                    return _DayCell(
                      day: day,
                      cell: cell,
                      isToday: isToday,
                      isSunday: isSunday,
                      isFestival: isFestival,
                      isHoliday: isHoliday,
                      isMuhurtha: isMuhurtha,
                      onTap: () => onDateSelected(date),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.cell,
    required this.isToday,
    required this.isSunday,
    required this.isFestival,
    required this.isHoliday,
    required this.isMuhurtha,
    required this.onTap,
  });

  final int day;
  final PanchangamMonthDayCell? cell;
  final bool isToday;
  final bool isSunday;
  final bool isFestival;
  final bool isHoliday;
  final bool isMuhurtha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final markers = cell?.vrataMarkers ?? const <PanchangamVrataType>{};
    final bg = isToday
        ? AlpBrandColors.homeGoldLight.withValues(alpha: 0.22)
        : CalendarEventColors.cellBackground(
            hasFestival: isFestival,
            hasHoliday: isHoliday,
            hasMuhurtham: isMuhurtha,
          );
    final borderColor = isToday
        ? AlpBrandColors.homeGold
        : AlpBrandColors.homeGoldBorder.withValues(alpha: 0.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: isToday ? 1.5 : 1),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSunday
                          ? const Color(0xFFC62828)
                          : AlpBrandColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (markers.contains(PanchangamVrataType.amavasai))
                        const _MarkerDot(filled: true),
                      if (markers.contains(PanchangamVrataType.pournami))
                        const _MarkerDot(filled: false),
                      if (markers.contains(PanchangamVrataType.ekadashi))
                        const Icon(Icons.circle, size: 5, color: Colors.black54),
                    ],
                  ),
                ],
              ),
              if (isMuhurtha)
                const Positioned(
                  top: 2,
                  right: 2,
                  child: _MuhurthaMarker(),
                ),
              if (isFestival && !isMuhurtha)
                Positioned(
                  top: 2,
                  left: 2,
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: CalendarEventColors.festival,
                  ),
                ),
              if (isHoliday)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Icon(
                    Icons.circle,
                    size: 6,
                    color: CalendarEventColors.holiday,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MuhurthaMarker extends StatelessWidget {
  const _MuhurthaMarker({this.size = 9});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.diamond_rounded,
      size: size,
      color: CalendarEventColors.muhurtham,
    );
  }
}

class _MarkerDot extends StatelessWidget {
  const _MarkerDot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? Colors.black87 : Colors.transparent,
        border: filled ? null : Border.all(color: Colors.black87, width: 1.2),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              gradient: AlpBrandColors.homeGoldGradient,
            ),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _CalendarEventGroupRow extends StatelessWidget {
  const _CalendarEventGroupRow({
    required this.date,
    required this.entries,
    required this.type,
    required this.isEnglish,
    required this.onTap,
  });

  final DateTime date;
  final List<CalendarEvent> entries;
  final CalendarEventType type;
  final bool isEnglish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = isEnglish ? 'en' : 'ta';
    final dayLabel = DateFormat('dd, EEEE', locale).format(date);
    final names =
        entries.map((e) => e.title(isEnglish: isEnglish)).join(', ');
    final color = CalendarEventColors.forType(type);

    return _ListRow(
      icon: CalendarEventColors.iconFor(type),
      iconColor: color,
      title: names,
      subtitle: dayLabel,
      onTap: onTap,
    );
  }
}

class _VrataRow extends StatelessWidget {
  const _VrataRow({
    required this.entry,
    required this.isEnglish,
    required this.onTap,
  });

  final PanchangamVrataEntry entry;
  final bool isEnglish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = isEnglish ? 'en' : 'ta';
    final dayLabel = DateFormat('dd, EEEE', locale).format(entry.date);
    final title = PanchangamMonthMapper.vrataLabel(
      entry.type,
      isEnglish: isEnglish,
    );

    return _ListRow(
      icon: _iconFor(entry.type),
      title: title,
      subtitle: dayLabel,
      onTap: onTap,
    );
  }

  IconData _iconFor(PanchangamVrataType type) {
    return switch (type) {
      PanchangamVrataType.amavasai => Icons.circle,
      PanchangamVrataType.pournami => Icons.circle_outlined,
      PanchangamVrataType.ekadashi => Icons.filter_1_outlined,
      PanchangamVrataType.chaturthi => Icons.filter_4_outlined,
      PanchangamVrataType.sashti => Icons.filter_6_outlined,
      PanchangamVrataType.pradosham => Icons.nightlight_round_outlined,
      PanchangamVrataType.kiruthigai => Icons.star_outline_rounded,
    };
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.leading,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: leading ??
                    Icon(
                      icon,
                      size: 18,
                      color: iconColor ?? AlpBrandColors.homeGold,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AlpBrandColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AlpBrandColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AlpBrandColors.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          color: AlpBrandColors.textSecondary,
        ),
      ),
    );
  }
}
