import 'package:flutter/material.dart';

import '../utils/dasha_date_formats.dart';
import '../models/dasha_level.dart';

/// Bottom sheet with full-precision dasha period timing.
void showDashaPeriodDetailSheet(
  BuildContext context, {
  required DashaLevel level,
  required String segmentLabel,
  required DateTime startAt,
  required DateTime endAt,
  required bool useTamil,
}) {
  final fullFormat = DashaDateFormats.detail;
  final duration = endAt.difference(startAt);
  final days = duration.inDays;
  final hours = duration.inHours % 24;

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${level.chipLabel(useTamil)} · $segmentLabel',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              level.levelTitle(useTamil),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _DetailLine(
              label: useTamil ? 'தொடக்கம்' : 'Start',
              value: fullFormat.format(startAt).toUpperCase(),
            ),
            const SizedBox(height: 8),
            _DetailLine(
              label: useTamil ? 'முடிவு' : 'End',
              value: fullFormat.format(endAt).toUpperCase(),
            ),
            const SizedBox(height: 8),
            _DetailLine(
              label: useTamil ? 'கால அளவு' : 'Duration',
              value: useTamil
                  ? '$days நாள் $hours மணி'
                  : '$days days $hours hours',
            ),
          ],
        ),
      );
    },
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
