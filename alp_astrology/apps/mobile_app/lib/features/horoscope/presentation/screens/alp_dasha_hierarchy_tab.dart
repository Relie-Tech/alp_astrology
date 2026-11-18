import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/widgets/app_language_builder.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/dasha_color_mapper.dart';
import '../mappers/dasha_label_mapper.dart';
import '../models/alp_dasha_ui_level.dart';
import '../providers/horoscope_alp_boundary_provider.dart';
import '../utils/dasha_date_formats.dart';
import '../widgets/alp_dasha_current_path_view.dart';
import '../widgets/alp_dasha_hero_card.dart';
import '../widgets/alp_dasha_row.dart';

/// Expandable ALP dasha hierarchy (Pada → Bhukti → … → Deham).
class AlpDashaHierarchyTab extends ConsumerStatefulWidget {
  const AlpDashaHierarchyTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;

  @override
  ConsumerState<AlpDashaHierarchyTab> createState() =>
      _AlpDashaHierarchyTabState();
}

class _AlpDashaHierarchyTabState extends ConsumerState<AlpDashaHierarchyTab> {
  static final DateFormat _shortDateFormat = DashaDateFormats.listRow;

  bool _showFullTimeline = false;
  final Set<String> _expandedKeys = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _expandActiveChain());
  }

  @override
  void didUpdateWidget(covariant AlpDashaHierarchyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventMoment != widget.eventMoment ||
        oldWidget.result != widget.result) {
      _expandedKeys.clear();
      _expandActiveChain();
    }
  }

  void _expandActiveChain() {
    final lagna = widget.result.lagnamResult.longitude;
    if (lagna == null) {
      return;
    }

    final query = HoroscopeAlpBoundaryQuery(
      birthDetails: widget.birthDetails,
      eventMoment: widget.eventMoment,
      birthLagnaLongitude: lagna,
    );
    final window = ref.read(horoscopeAlpBoundaryProvider(query));
    const dashaEngine = AlpDashaEngine();
    final timeline = dashaEngine.generate(padaWindow: window);
    final chain = AlpDashaLordResolver.activeBlockChain(
      timeline: timeline,
      moment: widget.eventMoment,
    );

    final isPaid = isPaidVersionNotifier.value;
    setState(() {
      for (final block in chain) {
        if (!isPaid && block.level.uiDepth >= 2) {
          continue;
        }
        if (block.children.isNotEmpty) {
          _expandedKeys.add(_blockKey(block));
        }
      }
    });
  }

  static String _blockKey(AlpDashaBlock block) {
    return '${block.level.name}-${block.sequence}-${block.startTime.millisecondsSinceEpoch}';
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final useTamil = !isEnglish;
        final lagna = widget.result.lagnamResult.longitude;
        if (lagna == null) {
          return Center(
            child: Text(
              isEnglish
                  ? 'ALP dasha data is not available.'
                  : 'ALP தசை தரவு கிடைக்கவில்லை.',
            ),
          );
        }

        final query = HoroscopeAlpBoundaryQuery(
          birthDetails: widget.birthDetails,
          eventMoment: widget.eventMoment,
          birthLagnaLongitude: lagna,
        );
        final window = ref.watch(horoscopeAlpBoundaryProvider(query));
        const dashaEngine = AlpDashaEngine();
        final timeline = dashaEngine.generate(padaWindow: window);
        final lordsByBlock = AlpDashaLordResolver.lordsByBlock(
          timeline: timeline,
          padaStartLongitude: window.padaStartLongitude,
        );
        final activeChain = AlpDashaLordResolver.activeBlockChain(
          timeline: timeline,
          moment: widget.eventMoment,
        );
        final activeKeys = activeChain.map(_blockKey).toSet();

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            AlpDashaHeroCard(
              activeChain: activeChain,
              lordsByBlock: lordsByBlock,
              eventMoment: widget.eventMoment,
              useTamil: useTamil,
              showFullTimeline: _showFullTimeline,
              onViewModeChanged: (full) =>
                  setState(() => _showFullTimeline = full),
            ),
            const SizedBox(height: 10),
            if (_showFullTimeline)
              Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                child: _AlpDashaBlockTree(
                  block: timeline.root,
                  lordsByBlock: lordsByBlock,
                  activeKeys: activeKeys,
                  expandedKeys: _expandedKeys,
                  useTamil: useTamil,
                  shortDateFormat: _shortDateFormat,
                  isPaid: isPaidVersionNotifier.value,
                  onToggle: (key, expanded) => setState(() {
                    expanded
                        ? _expandedKeys.add(key)
                        : _expandedKeys.remove(key);
                  }),
                ),
              )
            else
              AlpDashaCurrentPathView(
                timeline: timeline,
                lordsByBlock: lordsByBlock,
                activeChain: activeChain,
                useTamil: useTamil,
                shortDateFormat: _shortDateFormat,
                isPaid: isPaidVersionNotifier.value,
              ),
          ],
        );
      },
    );
  }
}

class _AlpDashaBlockTree extends StatelessWidget {
  const _AlpDashaBlockTree({
    required this.block,
    required this.lordsByBlock,
    required this.activeKeys,
    required this.expandedKeys,
    required this.useTamil,
    required this.shortDateFormat,
    required this.onToggle,
    this.isPaid = true,
    this.showDivider = false,
  });

  final AlpDashaBlock block;
  final Map<AlpDashaBlock, String> lordsByBlock;
  final Set<String> activeKeys;
  final Set<String> expandedKeys;
  final bool useTamil;
  final DateFormat shortDateFormat;
  final void Function(String key, bool expanded) onToggle;
  final bool isPaid;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final lord = lordsByBlock[block]!;
    final key = _AlpDashaHierarchyTabState._blockKey(block);
    final isExpandable = block.children.isNotEmpty;
    final isExpanded = expandedKeys.contains(key);
    final isCurrent = activeKeys.contains(key);
    final bg = _backgroundForLevel(block.level, lord);

    return Column(
      children: [
        if (showDivider) const Divider(height: 1),
        AlpDashaRow(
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
          isExpandable: isExpandable,
          isExpanded: isExpanded,
          isCurrentHighlight: isCurrent,
          showEndDate: block.level != AlpDashaLevel.pada,
          onExpandToggle: isExpandable
              ? () {
                  if (!isPaid && block.level.uiDepth >= 2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          useTamil
                              ? 'ஆழமான ALP தசா விரிவு Paid பதிப்பில் மட்டுமே கிடைக்கும்'
                              : 'Deep ALP dasha expansion is only available in paid version',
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
                  onToggle(key, !isExpanded);
                }
              : null,
        ),
        if (isExpanded)
          for (var i = 0; i < block.children.length; i++)
            _AlpDashaBlockTree(
              block: block.children[i],
              lordsByBlock: lordsByBlock,
              activeKeys: activeKeys,
              expandedKeys: expandedKeys,
              useTamil: useTamil,
              shortDateFormat: shortDateFormat,
              onToggle: onToggle,
              isPaid: isPaid,
              showDivider: i > 0,
            ),
      ],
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
