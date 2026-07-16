import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../domain/entities/calendar_event.dart';
import '../providers/calendar_providers.dart';
import '../theme/calendar_event_colors.dart';

/// Shows the next 10 offline calendar events.
class UpcomingEventsSection extends ConsumerWidget {
  const UpcomingEventsSection({
    required this.isEnglish,
    this.onEventTap,
    super.key,
  });

  final bool isEnglish;
  final ValueChanged<CalendarEvent>? onEventTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAsync = ref.watch(upcomingEventsProvider);

    return upcomingAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (events) {
        if (events.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: const BoxDecoration(
                  gradient: AlpBrandColors.primaryGradient,
                ),
                child: Text(
                  isEnglish
                      ? 'Upcoming Important Days'
                      : 'வரவிருக்கும் முக்கிய நாட்கள்',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  children: [
                    for (final event in events)
                      _UpcomingRow(
                        event: event,
                        isEnglish: isEnglish,
                        onTap: onEventTap == null
                            ? null
                            : () => onEventTap!(event),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.event,
    required this.isEnglish,
    this.onTap,
  });

  final CalendarEvent event;
  final bool isEnglish;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final locale = isEnglish ? 'en' : 'ta';
    final dateLabel = DateFormat('dd MMM', locale).format(event.date);
    final color = CalendarEventColors.forType(event.type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          child: Row(
            children: [
              Icon(
                CalendarEventColors.iconFor(event.type),
                size: 18,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  event.title(isEnglish: isEnglish),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
              Text(
                dateLabel,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AlpBrandColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
