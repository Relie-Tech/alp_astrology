import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/alp_dasha_ui_level.dart';
import 'alp_dasha_row.dart';

/// Linear view of the six active ALP dasha periods at [eventMoment].
class AlpDashaCurrentPathView extends StatelessWidget {
  const AlpDashaCurrentPathView({
    required this.timeline,
    required this.lordsByBlock,
    required this.activeChain,
    required this.useTamil,
    required this.shortDateFormat,
    this.isPaid = true,
    super.key,
  });

  final AlpDashaTimeline timeline;
  final Map<AlpDashaBlock, String> lordsByBlock;
  final List<AlpDashaBlock> activeChain;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final visibleChain = (!isPaid && activeChain.length > 3)
        ? activeChain.sublist(0, 3)
        : activeChain;

    final rows = visibleChain.map((block) {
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
          if (!isPaid && activeChain.length > 3) ...[
            const Divider(height: 1),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      useTamil
                          ? 'ஆழமான ALP தசா விவரங்கள் Paid பதிப்பில் மட்டுமே கிடைக்கும்'
                          : 'Deep ALP dasha details are available in Paid version only',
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.18),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: AlpBrandColors.homeGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        useTamil
                            ? 'ALP சூக்ஷ்மம் & பிராணம் (Paid பதிப்பில் மட்டும்)'
                            : 'ALP Sookshmam & Pranam (Paid version only)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AlpBrandColors.homeGold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AlpBrandColors.homeGold,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        useTamil ? 'திறக்க' : 'Unlock',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
