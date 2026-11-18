import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../mappers/dasha_color_mapper.dart';
import '../models/dasha_level.dart';
import 'dasha_period_detail_sheet.dart';

/// Single row in the dasha hierarchy list.
class DashaRow extends StatelessWidget {
  const DashaRow({
    required this.level,
    required this.segmentLabel,
    required this.lord,
    required this.startAt,
    required this.endAt,
    required this.useTamil,
    required this.shortDateFormat,
    this.depth = 0,
    this.backgroundColor,
    this.foregroundColor,
    this.isExpandable = false,
    this.isExpanded = false,
    this.isLocked = false,
    this.isCurrentHighlight = false,
    this.showEndDate = true,
    this.onExpandToggle,
    super.key,
  });

  final DashaLevel level;
  final String segmentLabel;
  final String lord;
  final DateTime startAt;
  final DateTime endAt;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final int depth;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isExpandable;
  final bool isExpanded;
  final bool isLocked;
  final bool isCurrentHighlight;
  final bool showEndDate;
  final VoidCallback? onExpandToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseBg = backgroundColor;
    final bg = isCurrentHighlight && baseBg != null
        ? DashaColorMapper.currentPeriodTint(baseBg)
        : backgroundColor;
    final accent = DashaColorMapper.lordAccent(lord);
    final showAccentBar = level.index <= DashaLevel.antardasha.index;
    final fg = foregroundColor ??
        (level.index <= DashaLevel.antardasha.index
            ? DashaColorMapper.hierarchyText
            : bg != null
                ? DashaColorMapper.onMatteBackground(bg)
                : theme.colorScheme.onSurface.withValues(alpha: 0.88));

    void openDetail() {
      showDashaPeriodDetailSheet(
        context,
        level: level,
        segmentLabel: segmentLabel,
        startAt: startAt,
        endAt: endAt,
        useTamil: useTamil,
      );
    }

    return Material(
      color: bg ?? theme.colorScheme.surface,
      child: InkWell(
        onTap: isExpandable ? onExpandToggle : openDetail,
        child: Container(
          decoration: BoxDecoration(
            border: isCurrentHighlight && level.index <= DashaLevel.antardasha.index
                ? Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.35),
                    width: 1.5,
                  )
                : isCurrentHighlight && baseBg != null
                    ? Border(
                        left: BorderSide(
                          color: DashaColorMapper.currentPeriodBorder(baseBg),
                          width: 3,
                        ),
                      )
                    : null,
          ),
          padding: EdgeInsets.fromLTRB(8 + depth * 12.0, 10, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showAccentBar)
                Container(
                  width: 4,
                  height: 36,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              _ExpandIndicator(
                isExpandable: isExpandable,
                isExpanded: isExpanded,
                isLocked: isLocked,
                color: fg,
              ),
              const SizedBox(width: 6),
              _LevelChip(label: level.chipLabel(useTamil), color: accent),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: Text(
                  segmentLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: GestureDetector(
                  onTap: openDetail,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          _shortDateRange(),
                          textAlign: TextAlign.right,
                          maxLines: 3,
                          softWrap: true,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: fg.withValues(alpha: 0.92),
                            height: 1.25,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.info_outline,
                          size: 14,
                          color: fg.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortDateRange() {
    final start = shortDateFormat.format(startAt).toUpperCase();
    if (!showEndDate) {
      return start;
    }
    final end = shortDateFormat.format(endAt).toUpperCase();
    return '$start → $end';
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _ExpandIndicator extends StatelessWidget {
  const _ExpandIndicator({
    required this.isExpandable,
    required this.isExpanded,
    required this.color,
    this.isLocked = false,
  });

  final bool isExpandable;
  final bool isExpanded;
  final Color color;
  final bool isLocked;

  static const double _size = 22;

  @override
  Widget build(BuildContext context) {
    if (!isExpandable) {
      return const SizedBox(width: _size, height: _size);
    }

    if (isLocked) {
      return SizedBox(
        width: _size,
        height: _size,
        child: Icon(
          Icons.lock_outline,
          size: 14,
          color: color.withValues(alpha: 0.65),
        ),
      );
    }

    return SizedBox(
      width: _size,
      height: _size,
      child: Icon(
        isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
        size: 20,
        color: color,
      ),
    );
  }
}
