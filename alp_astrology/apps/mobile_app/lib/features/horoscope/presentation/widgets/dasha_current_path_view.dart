import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../engine/models/dasha_calculation_result.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/dasha_level.dart';
import 'dasha_row.dart';

/// Linear view of only the five active dasha periods (MD → PR).
class DashaCurrentPathView extends StatelessWidget {
  const DashaCurrentPathView({
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    super.key,
  });

  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;

  @override
  Widget build(BuildContext context) {
    final md = dasha.currentMahadasha;
    final ad = dasha.currentAntardasha;
    final pd = dasha.currentPratyantardasha;
    final sk = dasha.currentSookshmadasha;
    final pr = dasha.currentPranadasha;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          DashaRow(
            level: DashaLevel.mahadasha,
            segmentLabel: DashaLabelMapper.segmentLabel(
              lord: md.lord,
              useTamil: useTamil,
            ),
            lord: md.lord,
            startAt: md.startAt,
            endAt: md.endAt,
            useTamil: useTamil,
            shortDateFormat: shortDateFormat,
            isCurrentHighlight: true,
            showEndDate: false,
          ),
          const Divider(height: 1),
          DashaRow(
            level: DashaLevel.antardasha,
            segmentLabel: DashaLabelMapper.segmentLabel(
              lord: ad.lord,
              useTamil: useTamil,
            ),
            lord: ad.lord,
            startAt: ad.startAt,
            endAt: ad.endAt,
            useTamil: useTamil,
            shortDateFormat: shortDateFormat,
            depth: 1,
            isCurrentHighlight: true,
          ),
          const Divider(height: 1),
          DashaRow(
            level: DashaLevel.pratyantardasha,
            segmentLabel: DashaLabelMapper.segmentLabel(
              lord: pd.lord,
              useTamil: useTamil,
            ),
            lord: pd.lord,
            startAt: pd.startAt,
            endAt: pd.endAt,
            useTamil: useTamil,
            shortDateFormat: shortDateFormat,
            depth: 2,
            backgroundColor: DashaColorMapper.pratyantardashaBackground(pd.lord),
            foregroundColor: DashaColorMapper.onMatteBackground(
              DashaColorMapper.pratyantardashaBackground(pd.lord),
            ),
            isCurrentHighlight: true,
          ),
          const Divider(height: 1),
          DashaRow(
            level: DashaLevel.sookshma,
            segmentLabel: DashaLabelMapper.segmentLabel(
              lord: sk.lord,
              useTamil: useTamil,
            ),
            lord: sk.lord,
            startAt: sk.startAt,
            endAt: sk.endAt,
            useTamil: useTamil,
            shortDateFormat: shortDateFormat,
            depth: 3,
            backgroundColor: DashaColorMapper.sookshmaBackground(sk.lord),
            foregroundColor: DashaColorMapper.onMatteBackground(
              DashaColorMapper.sookshmaBackground(sk.lord),
            ),
            isCurrentHighlight: true,
          ),
          const Divider(height: 1),
          DashaRow(
            level: DashaLevel.prana,
            segmentLabel: DashaLabelMapper.segmentLabel(
              lord: pr.lord,
              useTamil: useTamil,
            ),
            lord: pr.lord,
            startAt: pr.startAt,
            endAt: pr.endAt,
            useTamil: useTamil,
            shortDateFormat: shortDateFormat,
            depth: 4,
            backgroundColor: DashaColorMapper.pranaBackground(pr.lord),
            foregroundColor: DashaColorMapper.onMatteBackground(
              DashaColorMapper.pranaBackground(pr.lord),
            ),
            isCurrentHighlight: true,
          ),
        ],
      ),
    );
  }
}
