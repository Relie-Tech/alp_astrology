import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../domain/entities/horoscope_result.dart';
import '../utils/dasha_date_formats.dart';
import '../../engine/models/antardasha.dart';
import '../../engine/models/dasha_calculation_result.dart';
import '../../engine/models/mahadasha.dart';
import '../../engine/models/mahadasha_with_antardashas.dart';
import '../../engine/models/pranadasha.dart';
import '../../engine/models/pratyantardasha.dart';
import '../../engine/models/sookshmadasha.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/dasha_level.dart';
import '../widgets/dasha_current_path_view.dart';
import '../widgets/dasha_hero_card.dart';
import '../widgets/dasha_row.dart';

/// Expandable Vimshottari dasha hierarchy (MD → AD → PD → Sookshma → Prana).
class DashaHierarchyTab extends StatefulWidget {
  const DashaHierarchyTab({
    required this.result,
    this.isPaid,
    super.key,
  });

  final HoroscopeResult result;
  final bool? isPaid;

  @override
  State<DashaHierarchyTab> createState() => _DashaHierarchyTabState();
}

class _DashaHierarchyTabState extends State<DashaHierarchyTab> {
  static final DateFormat _shortDateFormat = DashaDateFormats.listRow;

  bool _showFullTimeline = false;
  final Set<int> _expandedMahadashaIndexes = <int>{};
  final Set<String> _expandedAntardashaKeys = <String>{};
  final Set<String> _expandedPratyantardashaKeys = <String>{};
  final Set<String> _expandedSookshmaKeys = <String>{};

  bool get _effectiveIsPaid => widget.isPaid ?? isPaidVersionNotifier.value;

  @override
  void initState() {
    super.initState();
    // Keep collapsed on load: dasa bukthi viewed as and when wanted
  }

  void _expandCurrentPeriods() {
    final isPaid = _effectiveIsPaid;
    final dasha = widget.result.dashaResult;
    final periods = dasha.antardashaTimeline.periods;

    for (var mdIndex = 0; mdIndex < periods.length; mdIndex++) {
      final period = periods[mdIndex];
      if (!_isSameMahadasha(period.mahadasha, dasha.currentMahadasha)) {
        continue;
      }

      _expandedMahadashaIndexes.add(mdIndex);

      for (final antardasha in period.antardashas) {
        if (!_isSameAntardasha(antardasha, dasha.currentAntardasha)) {
          continue;
        }

        final adKey = _antardashaKey(mdIndex, antardasha);
        _expandedAntardashaKeys.add(adKey);

        if (isPaid) {
          for (final pratyantardasha in antardasha.pratyantardashas) {
            if (!_isSamePratyantardasha(
              pratyantardasha,
              dasha.currentPratyantardasha,
            )) {
              continue;
            }

            final pdKey = _pratyantardashaKey(adKey, pratyantardasha);
            _expandedPratyantardashaKeys.add(pdKey);

            for (final sookshma in pratyantardasha.sookshmadashas) {
              if (_isSameSookshma(sookshma, dasha.currentSookshmadasha)) {
                _expandedSookshmaKeys.add(_sookshmaKey(pdKey, sookshma));
              }
            }
          }
        }
        break;
      }
      break;
    }
  }

  String _antardashaKey(int mdIndex, Antardasha antardasha) {
    return '$mdIndex-${antardasha.startAt.millisecondsSinceEpoch}';
  }

  String _pratyantardashaKey(String adKey, Pratyantardasha pratyantardasha) {
    return '$adKey-${pratyantardasha.startAt.millisecondsSinceEpoch}';
  }

  String _sookshmaKey(String pdKey, Sookshmadasha sookshma) {
    return '$pdKey-${sookshma.startAt.millisecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final useTamil = !isEnglish;
        final isPaid = _effectiveIsPaid;
        final dasha = widget.result.dashaResult;
        final periods = dasha.antardashaTimeline.periods;

        if (periods.isEmpty) {
          return Center(
            child: Text(
              isEnglish ? 'Dasha data is not available.' : 'தசை தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            DashaHeroCard(
              dasha: dasha,
              useTamil: useTamil,
              showFullTimeline: _showFullTimeline,
              isPaid: isPaid,
              onViewModeChanged: (full) => setState(() => _showFullTimeline = full),
            ),
            const SizedBox(height: 10),
            if (_showFullTimeline) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          if (_expandedMahadashaIndexes.isEmpty) {
                            _expandCurrentPeriods();
                          } else {
                            _expandedMahadashaIndexes.clear();
                            _expandedAntardashaKeys.clear();
                            _expandedPratyantardashaKeys.clear();
                            _expandedSookshmaKeys.clear();
                          }
                        });
                      },
                      icon: Icon(
                        _expandedMahadashaIndexes.isEmpty
                            ? Icons.unfold_more
                            : Icons.unfold_less,
                        size: 16,
                        color: AlpBrandColors.homeGold,
                      ),
                      label: Text(
                        _expandedMahadashaIndexes.isEmpty
                            ? (useTamil ? 'நடப்பு தசை விரி' : 'Expand Current')
                            : (useTamil ? 'அனைத்தும் சுருக்கு' : 'Collapse All'),
                        style: TextStyle(
                          color: AlpBrandColors.homeGold,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
                  ),
                  boxShadow: AlpBrandColors.homeCardShadow,
                ),
                child: Column(
                  children: [
                    for (var mdIndex = 0; mdIndex < periods.length; mdIndex++)
                      _MahadashaSection(
                        mdIndex: mdIndex,
                        period: periods[mdIndex],
                        dasha: dasha,
                        useTamil: useTamil,
                        shortDateFormat: _shortDateFormat,
                        isExpanded: _expandedMahadashaIndexes.contains(mdIndex),
                        expandedAntardashaKeys: _expandedAntardashaKeys,
                        expandedPratyantardashaKeys: _expandedPratyantardashaKeys,
                        expandedSookshmaKeys: _expandedSookshmaKeys,
                        showDivider: mdIndex < periods.length - 1,
                        isPaid: isPaid,
                        antardashaKeyBuilder: (ad) => _antardashaKey(mdIndex, ad),
                        pratyantardashaKeyBuilder: (adKey, pd) =>
                            _pratyantardashaKey(adKey, pd),
                        sookshmaKeyBuilder: (pdKey, sookshma) =>
                            _sookshmaKey(pdKey, sookshma),
                        onMahadashaToggle: (expanded) => setState(() {
                          expanded
                              ? _expandedMahadashaIndexes.add(mdIndex)
                              : _expandedMahadashaIndexes.remove(mdIndex);
                        }),
                        onAntardashaToggle: (key, expanded) => setState(() {
                          expanded
                              ? _expandedAntardashaKeys.add(key)
                              : _expandedAntardashaKeys.remove(key);
                        }),
                        onPratyantardashaToggle: (key, expanded) => setState(() {
                          expanded
                              ? _expandedPratyantardashaKeys.add(key)
                              : _expandedPratyantardashaKeys.remove(key);
                        }),
                        onSookshmaToggle: (key, expanded) => setState(() {
                          expanded
                              ? _expandedSookshmaKeys.add(key)
                              : _expandedSookshmaKeys.remove(key);
                        }),
                      ),
                  ],
                ),
              ),
            ] else
              DashaCurrentPathView(
                dasha: dasha,
                useTamil: useTamil,
                shortDateFormat: _shortDateFormat,
                isPaid: isPaid,
              ),
          ],
        );
      },
    );
  }

  bool _isSameMahadasha(Mahadasha a, Mahadasha b) =>
      a.lord == b.lord && a.startAt == b.startAt;

  bool _isSameAntardasha(Antardasha a, Antardasha b) =>
      a.lord == b.lord &&
      a.mahadashaLord == b.mahadashaLord &&
      a.startAt == b.startAt;

  bool _isSamePratyantardasha(Pratyantardasha a, Pratyantardasha b) =>
      a.lord == b.lord &&
      a.antardashaLord == b.antardashaLord &&
      a.mahadashaLord == b.mahadashaLord &&
      a.startAt == b.startAt;

  bool _isSameSookshma(Sookshmadasha a, Sookshmadasha b) =>
      a.lord == b.lord &&
      a.pratyantardashaLord == b.pratyantardashaLord &&
      a.antardashaLord == b.antardashaLord &&
      a.mahadashaLord == b.mahadashaLord &&
      a.startAt == b.startAt;
}

class _MahadashaSection extends StatelessWidget {
  const _MahadashaSection({
    required this.mdIndex,
    required this.period,
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    required this.isExpanded,
    required this.expandedAntardashaKeys,
    required this.expandedPratyantardashaKeys,
    required this.expandedSookshmaKeys,
    required this.showDivider,
    required this.antardashaKeyBuilder,
    required this.pratyantardashaKeyBuilder,
    required this.sookshmaKeyBuilder,
    required this.onMahadashaToggle,
    required this.onAntardashaToggle,
    required this.onPratyantardashaToggle,
    required this.onSookshmaToggle,
    this.isPaid = true,
  });

  final int mdIndex;
  final MahadashaWithAntardashas period;
  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isExpanded;
  final Set<String> expandedAntardashaKeys;
  final Set<String> expandedPratyantardashaKeys;
  final Set<String> expandedSookshmaKeys;
  final bool showDivider;
  final String Function(Antardasha) antardashaKeyBuilder;
  final String Function(String, Pratyantardasha) pratyantardashaKeyBuilder;
  final String Function(String, Sookshmadasha) sookshmaKeyBuilder;
  final ValueChanged<bool> onMahadashaToggle;
  final void Function(String, bool) onAntardashaToggle;
  final void Function(String, bool) onPratyantardashaToggle;
  final void Function(String, bool) onSookshmaToggle;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final md = period.mahadasha;
    final isCurrentMd = md.lord == dasha.currentMahadasha.lord &&
        md.startAt == dasha.currentMahadasha.startAt;

    return Column(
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
          isExpandable: true,
          isExpanded: isExpanded,
          isCurrentHighlight: isCurrentMd,
          showEndDate: false,
          onExpandToggle: () => onMahadashaToggle(!isExpanded),
        ),
        if (isExpanded)
          for (final ad in period.antardashas)
            _AntardashaSection(
              adKey: antardashaKeyBuilder(ad),
              period: period,
              antardasha: ad,
              dasha: dasha,
              useTamil: useTamil,
              shortDateFormat: shortDateFormat,
              isExpanded: expandedAntardashaKeys.contains(antardashaKeyBuilder(ad)),
              expandedPratyantardashaKeys: expandedPratyantardashaKeys,
              expandedSookshmaKeys: expandedSookshmaKeys,
              showDivider: false,
              isPaid: isPaid,
              pratyantardashaKeyBuilder: pratyantardashaKeyBuilder,
              sookshmaKeyBuilder: sookshmaKeyBuilder,
              onAntardashaToggle: onAntardashaToggle,
              onPratyantardashaToggle: onPratyantardashaToggle,
              onSookshmaToggle: onSookshmaToggle,
            ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _AntardashaSection extends StatelessWidget {
  const _AntardashaSection({
    required this.adKey,
    required this.period,
    required this.antardasha,
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    required this.isExpanded,
    required this.expandedPratyantardashaKeys,
    required this.expandedSookshmaKeys,
    required this.pratyantardashaKeyBuilder,
    required this.sookshmaKeyBuilder,
    required this.onAntardashaToggle,
    required this.onPratyantardashaToggle,
    required this.onSookshmaToggle,
    this.showDivider = false,
    this.isPaid = true,
  });

  final String adKey;
  final MahadashaWithAntardashas period;
  final Antardasha antardasha;
  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isExpanded;
  final Set<String> expandedPratyantardashaKeys;
  final Set<String> expandedSookshmaKeys;
  final String Function(String, Pratyantardasha) pratyantardashaKeyBuilder;
  final String Function(String, Sookshmadasha) sookshmaKeyBuilder;
  final void Function(String, bool) onAntardashaToggle;
  final void Function(String, bool) onPratyantardashaToggle;
  final void Function(String, bool) onSookshmaToggle;
  final bool showDivider;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final isCurrentAd = antardasha.lord == dasha.currentAntardasha.lord &&
        antardasha.mahadashaLord == dasha.currentAntardasha.mahadashaLord &&
        antardasha.startAt == dasha.currentAntardasha.startAt;

    return Column(
      children: [
        DashaRow(
          level: DashaLevel.antardasha,
          segmentLabel: DashaLabelMapper.segmentLabel(
            lord: antardasha.lord,
            useTamil: useTamil,
          ),
          lord: antardasha.lord,
          startAt: antardasha.startAt,
          endAt: antardasha.endAt,
          useTamil: useTamil,
          shortDateFormat: shortDateFormat,
          depth: 1,
          isExpandable: true,
          isExpanded: isExpanded,
          isCurrentHighlight: isCurrentAd,
          onExpandToggle: () => onAntardashaToggle(adKey, !isExpanded),
        ),
        if (isExpanded)
          for (final pd in antardasha.pratyantardashas)
            _PratyantardashaSection(
              pdKey: pratyantardashaKeyBuilder(adKey, pd),
              period: period,
              antardasha: antardasha,
              pratyantardasha: pd,
              dasha: dasha,
              useTamil: useTamil,
              shortDateFormat: shortDateFormat,
              isExpanded: expandedPratyantardashaKeys.contains(
                pratyantardashaKeyBuilder(adKey, pd),
              ),
              expandedSookshmaKeys: expandedSookshmaKeys,
              sookshmaKeyBuilder: sookshmaKeyBuilder,
              isPaid: isPaid,
              onPratyantardashaToggle: onPratyantardashaToggle,
              onSookshmaToggle: onSookshmaToggle,
            ),
      ],
    );
  }
}

class _PratyantardashaSection extends StatelessWidget {
  const _PratyantardashaSection({
    required this.pdKey,
    required this.period,
    required this.antardasha,
    required this.pratyantardasha,
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    required this.isExpanded,
    required this.expandedSookshmaKeys,
    required this.sookshmaKeyBuilder,
    required this.onPratyantardashaToggle,
    required this.onSookshmaToggle,
    this.isPaid = true,
  });

  final String pdKey;
  final MahadashaWithAntardashas period;
  final Antardasha antardasha;
  final Pratyantardasha pratyantardasha;
  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isExpanded;
  final Set<String> expandedSookshmaKeys;
  final String Function(String, Sookshmadasha) sookshmaKeyBuilder;
  final void Function(String, bool) onPratyantardashaToggle;
  final void Function(String, bool) onSookshmaToggle;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final isCurrentPd = pratyantardasha.lord == dasha.currentPratyantardasha.lord &&
        pratyantardasha.antardashaLord == dasha.currentPratyantardasha.antardashaLord &&
        pratyantardasha.mahadashaLord == dasha.currentPratyantardasha.mahadashaLord &&
        pratyantardasha.startAt == dasha.currentPratyantardasha.startAt;
    final pdBg = DashaColorMapper.pratyantardashaBackground(pratyantardasha.lord);

    return Column(
      children: [
        DashaRow(
          level: DashaLevel.pratyantardasha,
          segmentLabel: DashaLabelMapper.segmentLabel(
            lord: pratyantardasha.lord,
            useTamil: useTamil,
          ),
          lord: pratyantardasha.lord,
          startAt: pratyantardasha.startAt,
          endAt: pratyantardasha.endAt,
          useTamil: useTamil,
          shortDateFormat: shortDateFormat,
          depth: 2,
          backgroundColor: pdBg,
          foregroundColor: DashaColorMapper.onMatteBackground(pdBg),
          isExpandable: true,
          isExpanded: isExpanded,
          isLocked: !isPaid,
          isCurrentHighlight: isCurrentPd,
          onExpandToggle: () {
            if (!isPaid) {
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
              return;
            }
            onPratyantardashaToggle(pdKey, !isExpanded);
          },
        ),
        if (isExpanded && isPaid)
          for (final sookshma in pratyantardasha.sookshmadashas)
            _SookshmaSection(
              skKey: sookshmaKeyBuilder(pdKey, sookshma),
              sookshma: sookshma,
              dasha: dasha,
              useTamil: useTamil,
              shortDateFormat: shortDateFormat,
              isExpanded: expandedSookshmaKeys.contains(
                sookshmaKeyBuilder(pdKey, sookshma),
              ),
              isPaid: isPaid,
              onSookshmaToggle: onSookshmaToggle,
            ),
      ],
    );
  }
}

class _SookshmaSection extends StatelessWidget {
  const _SookshmaSection({
    required this.skKey,
    required this.sookshma,
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
    required this.isExpanded,
    required this.onSookshmaToggle,
    this.isPaid = true,
  });

  final String skKey;
  final Sookshmadasha sookshma;
  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final bool isExpanded;
  final void Function(String, bool) onSookshmaToggle;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final isCurrentSk = _isSameSookshma(sookshma, dasha.currentSookshmadasha);
    final skBg = DashaColorMapper.sookshmaBackground(sookshma.lord);

    return Column(
      children: [
        DashaRow(
          level: DashaLevel.sookshma,
          segmentLabel: DashaLabelMapper.segmentLabel(
            lord: sookshma.lord,
            useTamil: useTamil,
          ),
          lord: sookshma.lord,
          startAt: sookshma.startAt,
          endAt: sookshma.endAt,
          useTamil: useTamil,
          shortDateFormat: shortDateFormat,
          depth: 3,
          backgroundColor: skBg,
          foregroundColor: DashaColorMapper.onMatteBackground(skBg),
          isExpandable: true,
          isExpanded: isExpanded,
          isCurrentHighlight: isCurrentSk,
          onExpandToggle: isPaid ? () => onSookshmaToggle(skKey, !isExpanded) : null,
        ),
        if (isExpanded && isPaid)
          for (final prana in sookshma.pranadashas)
            _PranaRow(
              prana: prana,
              dasha: dasha,
              useTamil: useTamil,
              shortDateFormat: shortDateFormat,
            ),
      ],
    );
  }

  bool _isSameSookshma(Sookshmadasha a, Sookshmadasha b) =>
      a.lord == b.lord &&
      a.pratyantardashaLord == b.pratyantardashaLord &&
      a.antardashaLord == b.antardashaLord &&
      a.mahadashaLord == b.mahadashaLord &&
      a.startAt == b.startAt;
}

class _PranaRow extends StatelessWidget {
  const _PranaRow({
    required this.prana,
    required this.dasha,
    required this.useTamil,
    required this.shortDateFormat,
  });

  final Pranadasha prana;
  final DashaCalculationResult dasha;
  final bool useTamil;
  final DateFormat shortDateFormat;

  @override
  Widget build(BuildContext context) {
    final prBg = DashaColorMapper.pranaBackground(prana.lord);
    final isCurrent = _isSamePrana(prana, dasha.currentPranadasha);

    return DashaRow(
      level: DashaLevel.prana,
      segmentLabel: DashaLabelMapper.segmentLabel(
        lord: prana.lord,
        useTamil: useTamil,
      ),
      lord: prana.lord,
      startAt: prana.startAt,
      endAt: prana.endAt,
      useTamil: useTamil,
      shortDateFormat: shortDateFormat,
      depth: 4,
      backgroundColor: prBg,
      foregroundColor: DashaColorMapper.onMatteBackground(prBg),
      isCurrentHighlight: isCurrent,
    );
  }

  bool _isSamePrana(Pranadasha a, Pranadasha b) =>
      a.lord == b.lord &&
      a.sookshmaLord == b.sookshmaLord &&
      a.pratyantardashaLord == b.pratyantardashaLord &&
      a.antardashaLord == b.antardashaLord &&
      a.mahadashaLord == b.mahadashaLord &&
      a.startAt == b.startAt;
}
