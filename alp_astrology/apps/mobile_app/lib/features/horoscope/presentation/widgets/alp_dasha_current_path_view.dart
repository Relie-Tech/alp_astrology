import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/alp_dasha_ui_level.dart';
import '../utils/dasha_date_formats.dart';
import 'alp_dasha_row.dart';

/// Linear view of the six active ALP dasha periods at [eventMoment].
class AlpDashaCurrentPathView extends StatelessWidget {
  const AlpDashaCurrentPathView({
    required this.timeline,
    required this.lordsByBlock,
    required this.activeChain,
    required this.useTamil,
    required this.shortDateFormat,
    super.key,
  });

  final AlpDashaTimeline timeline;
  final Map<AlpDashaBlock, String> lordsByBlock;
  final List<AlpDashaBlock> activeChain;
  final bool useTamil;
  final DateFormat shortDateFormat;

  @override
  Widget build(BuildContext context) {
    final rows = activeChain.map((block) {
      final lord = lordsByBlock[block]!;
      final bg = _backgroundForLevel(block.level, lord);
      return AlpDashaRow(
        level: block.level,
        segmentLabel: DashaLabelMapper.segmentLabel(
          lord: lord,
          useTamil: useTamil,
        ),
        lord: lord,
        startAt: block.startTime,
        endAt: block.endTime,
        useTamil: useTamil,
        shortDateFormat: shortDateFormat,
        depth: block.level.uiDepth,
        backgroundColor: bg,
        foregroundColor:
            bg == null ? null : DashaColorMapper.onMatteBackground(bg),
        isCurrentHighlight: true,
        showEndDate: block.level != AlpDashaLevel.pada,
      );
    }).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Color? _backgroundForLevel(AlpDashaLevel level, String lord) {
    return switch (level) {
      AlpDashaLevel.pada || AlpDashaLevel.bhukti => null,
      AlpDashaLevel.antaram => DashaColorMapper.pratyantardashaBackground(lord),
      AlpDashaLevel.sookshmam => DashaColorMapper.sookshmaBackground(lord),
      AlpDashaLevel.pranam || AlpDashaLevel.deham =>
        DashaColorMapper.pranaBackground(lord),
    };
  }
}
