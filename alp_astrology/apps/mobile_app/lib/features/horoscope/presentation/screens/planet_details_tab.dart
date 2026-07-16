import 'package:flutter/material.dart';

import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/astrology_display_mapper.dart';
import '../mappers/planet_details_mapper.dart';
import '../models/planet_detail_row.dart';

/// Planet details tab with responsive table / card layout.
class PlanetDetailsTab extends StatelessWidget {
  const PlanetDetailsTab({
    required this.result,
    super.key,
  });

  final HoroscopeResult result;

  @override
  Widget build(BuildContext context) {
    final rows = PlanetDetailsMapper.fromHoroscopeResult(result);

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        if (rows.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                isEnglish
                    ? 'No planetary data available.'
                    : 'கிரக தரவு கிடைக்கவில்லை.',
              ),
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final useTable = AlpBreakpoints.useTableLayout(constraints.maxWidth);
            final padding = AlpResponsive.pagePadding(context).copyWith(top: 12);

            return ListView(
              padding: padding,
              children: [
                _PlanetDetailsHeader(count: rows.length, isEnglish: isEnglish),
                const SizedBox(height: 12),
                if (useTable)
                  _PlanetDetailsTable(rows: rows, isEnglish: isEnglish)
                else
                  _PlanetDetailsCardList(rows: rows, isEnglish: isEnglish),
              ],
            );
          },
        );
      },
    );
  }
}

class _PlanetDetailsHeader extends StatelessWidget {
  const _PlanetDetailsHeader({
    required this.count,
    required this.isEnglish,
  });

  final int count;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              Icons.public,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEnglish ? 'Planetary Positions' : 'கிரக நிலைகள்',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEnglish
                        ? 'Lahiri sidereal · $count grahas'
                        : 'லகிரி சைடரியல் · $count கிரகங்கள்',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanetDetailsTable extends StatelessWidget {
  const _PlanetDetailsTable({
    required this.rows,
    required this.isEnglish,
  });

  final List<PlanetDetailRow> rows;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onPrimaryContainer,
      letterSpacing: 0.2,
    );
    final cellStyle = theme.textTheme.bodyMedium;
    final longitudeStyle = cellStyle?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w500,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 720),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              theme.colorScheme.primaryContainer,
            ),
            headingTextStyle: headerStyle,
            dataTextStyle: cellStyle,
            columnSpacing: 20,
            horizontalMargin: 16,
            columns: [
              DataColumn(label: Text(isEnglish ? 'Planet' : 'கிரகம்')),
              DataColumn(label: Text(isEnglish ? 'Longitude' : 'தீர்க்கரேகை')),
              DataColumn(label: Text(isEnglish ? 'Rasi' : 'ராசி')),
              DataColumn(label: Text(isEnglish ? 'Nakshatra' : 'நட்சத்திரம்')),
              DataColumn(
                label: Text(isEnglish ? 'Pada' : 'பாதம்'),
                numeric: true,
              ),
              DataColumn(label: Text(isEnglish ? 'Status' : 'நிலை')),
            ],
            rows: [
              for (var index = 0; index < rows.length; index++)
                _dataRow(
                  context,
                  rows[index],
                  index.isOdd,
                  longitudeStyle,
                  isEnglish,
                ),
            ],
          ),
        ),
      ),
    );
  }

  DataRow _dataRow(
    BuildContext context,
    PlanetDetailRow row,
    bool shaded,
    TextStyle? longitudeStyle,
    bool isEnglish,
  ) {
    final theme = Theme.of(context);

    return DataRow(
      color: WidgetStateProperty.all(
        shaded
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)
            : null,
      ),
      cells: [
        DataCell(
          Text(
            AstrologyDisplayMapper.planet(row.planetName, isEnglish: isEnglish),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(Text(row.longitudeLabel, style: longitudeStyle)),
        DataCell(
          Text(AstrologyDisplayMapper.sign(row.rasi, isEnglish: isEnglish)),
        ),
        DataCell(
          Text(
            AstrologyDisplayMapper.nakshatra(row.nakshatra, isEnglish: isEnglish),
          ),
        ),
        DataCell(Text(row.padaLabel)),
        DataCell(_RetrogradeBadge(isRetrograde: row.isRetrograde)),
      ],
    );
  }
}

class _PlanetDetailsCardList extends StatelessWidget {
  const _PlanetDetailsCardList({
    required this.rows,
    required this.isEnglish,
  });

  final List<PlanetDetailRow> rows;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          _PlanetDetailCard(row: rows[index], isEnglish: isEnglish),
          if (index < rows.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _PlanetDetailCard extends StatelessWidget {
  const _PlanetDetailCard({
    required this.row,
    required this.isEnglish,
  });

  final PlanetDetailRow row;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AstrologyDisplayMapper.planet(
                      row.planetName,
                      isEnglish: isEnglish,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _RetrogradeBadge(isRetrograde: row.isRetrograde),
              ],
            ),
            const Divider(height: 20),
            _DetailField(
              label: isEnglish ? 'Longitude' : 'தீர்க்கரேகை',
              value: row.longitudeLabel,
            ),
            _DetailField(
              label: isEnglish ? 'Rasi' : 'ராசி',
              value: AstrologyDisplayMapper.sign(row.rasi, isEnglish: isEnglish),
            ),
            _DetailField(
              label: isEnglish ? 'Nakshatra' : 'நட்சத்திரம்',
              value: AstrologyDisplayMapper.nakshatra(
                row.nakshatra,
                isEnglish: isEnglish,
              ),
            ),
            _DetailField(
              label: isEnglish ? 'Pada' : 'பாதம்',
              value: row.padaLabel,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                fontFeatures: label == 'Longitude' || label == 'தீர்க்கரேகை'
                    ? const [FontFeature.tabularFigures()]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RetrogradeBadge extends StatelessWidget {
  const _RetrogradeBadge({required this.isRetrograde});

  final bool isRetrograde;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isRetrograde
        ? theme.colorScheme.error
        : theme.colorScheme.tertiary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        isRetrograde ? 'R' : 'D',
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
