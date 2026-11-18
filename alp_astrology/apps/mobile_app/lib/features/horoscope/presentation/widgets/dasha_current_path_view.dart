import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../engine/models/dasha_calculation_result.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/dasha_level.dart';
import 'dasha_row.dart';

/// Linear view of only the active dasha periods (MD → PR).
class DashaCurrentPathView extends StatelessWidget {
  const DashaCurrentPathView({
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    this.isPaid = true,
    super.key,
  });

  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isPaid;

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
          if (isPaid) ...[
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
          ] else
            InkWell(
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
                            ? 'சூட்சும & பிராண தசை (Paid பதிப்பில் மட்டும்)'
                            : 'Sookshma & Prana Dasha (Paid version only)',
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
      ),
    );
  }
}
