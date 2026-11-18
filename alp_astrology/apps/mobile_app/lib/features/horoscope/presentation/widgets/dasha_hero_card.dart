import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../engine/models/dasha_calculation_result.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/dasha_level.dart';
import '../utils/dasha_date_formats.dart';

/// Sticky-style hero showing the active dasha path, progress, and view toggle.
class DashaHeroCard extends StatelessWidget {
  const DashaHeroCard({
    required this.dasha,
    required this.useTamil,
    required this.showFullTimeline,
    required this.onViewModeChanged,
    this.isPaid = true,
    super.key,
  });

  final DashaCalculationResult dasha;
  final bool useTamil;
  final bool showFullTimeline;
  final ValueChanged<bool> onViewModeChanged;
  final bool isPaid;

  static final DateFormat _shortEndFormat = DashaDateFormats.listRow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var segments = DashaLabelMapper.currentPathSegments(
      mahadashaLord: dasha.currentMahadasha.lord,
      antardashaLord: dasha.currentAntardasha.lord,
      pratyantardashaLord: dasha.currentPratyantardasha.lord,
      sookshmaLord: dasha.currentSookshmadasha.lord,
      pranaLord: dasha.currentPranadasha.lord,
      useTamil: useTamil,
    );
    var lords = <String>[
      dasha.currentMahadasha.lord,
      dasha.currentAntardasha.lord,
      dasha.currentPratyantardasha.lord,
      dasha.currentSookshmadasha.lord,
      dasha.currentPranadasha.lord,
    ];
    var levels = DashaLevel.values;

    if (!isPaid && segments.length > 3) {
      segments = segments.sublist(0, 3);
      lords = lords.sublist(0, 3);
      levels = levels.sublist(0, 3);
    }

    final activeLord = isPaid
        ? dasha.currentPranadasha.lord
        : dasha.currentPratyantardasha.lord;
    final activeStart = isPaid
        ? dasha.currentPranadasha.startAt
        : dasha.currentPratyantardasha.startAt;
    final activeEnd = isPaid
        ? dasha.currentPranadasha.endAt
        : dasha.currentPratyantardasha.endAt;
    final progress = _progressFor(
      start: activeStart,
      end: activeEnd,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              useTamil ? 'இப்போது நடக்கும் தசை' : 'Active Dasha Path',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    _PathChip(
                      level: levels[i],
                      label: segments[i],
                      lord: lords[i],
                      useTamil: useTamil,
                    ),
                    if (i < segments.length - 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                  if (!isPaid) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              useTamil
                                  ? 'சூட்சும தசை மற்றும் பிராண தசை விவரங்கள் Paid பதிப்பில் மட்டுமே கிடைக்கும்'
                                  : 'Sookshma and Prana dasha details are available in Paid version only',
                            ),
                            action: SnackBarAction(
                              label: useTamil ? 'மேம்படுத்து' : 'Upgrade',
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const PurchasePage(),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: AlpBrandColors.homeGoldBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 11,
                              color: AlpBrandColors.homeGold,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              useTamil ? 'சூ/ப்ர' : 'SK/PR',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AlpBrandColors.homeGold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: DashaColorMapper.lordAccent(activeLord),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  useTamil
                      ? '${(progress * 100).round()}% முடிந்தது'
                      : '${(progress * 100).round()}% elapsed',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  useTamil
                      ? 'முடிவு: ${_shortEndFormat.format(activeEnd).toUpperCase()}'
                      : 'Ends: ${_shortEndFormat.format(activeEnd).toUpperCase()}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(useTamil ? 'இப்போது' : 'Now'),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(useTamil ? 'முழு தசை' : 'Full'),
                ),
              ],
              selected: {showFullTimeline},
              onSelectionChanged: (s) => onViewModeChanged(s.first),
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return AlpBrandColors.homeGold;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return AlpBrandColors.homeGold;
                  }
                  return Colors.transparent;
                }),
                side: WidgetStateProperty.all(
                  BorderSide(color: AlpBrandColors.homeGoldBorder),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _progressFor({
    required DateTime start,
    required DateTime end,
  }) {
    final now = DateTime.now();
    if (!now.isAfter(start) || !end.isAfter(start)) {
      return 0;
    }
    if (!now.isBefore(end)) {
      return 1;
    }
    final total = end.difference(start).inMicroseconds;
    if (total <= 0) {
      return 0;
    }
    return (now.difference(start).inMicroseconds / total).clamp(0.0, 1.0);
  }
}

class _PathChip extends StatelessWidget {
  const _PathChip({
    required this.level,
    required this.label,
    required this.lord,
    required this.useTamil,
  });

  final DashaLevel level;
  final String label;
  final String lord;
  final bool useTamil;

  @override
  Widget build(BuildContext context) {
    final accent = DashaColorMapper.lordAccent(lord);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            level.chipLabel(useTamil),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
