import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_premium_form_scope.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../../shared/widgets/paid_feature_gate_page.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../../../panchangam/presentation/mappers/panchangam_transit_mapper.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../providers/planet_rasi_transit_provider.dart';

/// Home → Transit Data (cream/gold theme; follows Preferences language).
class TransitDataPage extends ConsumerWidget {
  const TransitDataPage({super.key});

  static final DateFormat _stampFormat = DateFormat('dd-MMM-yyyy HH:mm:ss');
  static const Color _vakramAccent = Color(0xFF9A3412);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPaid = isPaidVersionNotifier.value;
    if (!isPaid) {
      return const PaidFeatureGatePage(
        titleEnglish: 'Transit Data',
        titleTamil: 'கோச்சாரம்',
      );
    }

    final async = ref.watch(planetRasiTransitProvider);

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        final isEnglish = languageCode == 'en';

        return Scaffold(
          key: ValueKey<String>('transit-page-$languageCode'),
          backgroundColor: AlpBrandColors.homeCream,
          appBar: const AlpGradientAppBar(
            title: 'Transit Data',
          ),
          body: AlpPremiumFormScope(
            child: AlpResponsiveScreen(
              top: false,
              child: Stack(
                children: [
                  const AlpScreenWatermark(),
                  RefreshIndicator(
                    color: AlpBrandColors.homeGold,
                    onRefresh: () async {
                      ref.invalidate(planetRasiTransitProvider);
                      await ref.read(planetRasiTransitProvider.future);
                    },
                    child: async.when(
                      loading: () => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.35,
                          ),
                          const Center(
                            child: CircularProgressIndicator(
                              color: AlpBrandColors.homeGold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Calculating transit windows…',
                              style: AlpTypography.forLanguage(
                                isEnglish: isEnglish,
                              ),
                            ),
                          ),
                        ],
                      ),
                      error: (error, _) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AlpResponsive.pagePadding(context),
                        children: [
                          const SizedBox(height: 48),
                          Text(
                            'Unable to calculate transit data.\n$error',
                            textAlign: TextAlign.center,
                            style: AlpTypography.forLanguage(
                              isEnglish: isEnglish,
                            ),
                          ),
                        ],
                      ),
                      data: (snapshot) {
                        final isWide = AlpResponsive.isWideStudio(context);
                        return Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isWide ? 1140 : double.infinity,
                            ),
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: AlpResponsive.pagePadding(context).copyWith(
                                top: 10,
                                bottom: 24,
                              ),
                              children: [
                                Text(
                                  'Reference: ${PanchangamTransitMapper.defaultCity}',
                                  style: AlpTypography.forLanguage(
                                    isEnglish: isEnglish,
                                  ).copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AlpBrandColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                if (isWide)
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    children: [
                                      for (final row in snapshot.rows)
                                        SizedBox(
                                          width: 530,
                                          child: _TransitPlanetCard(
                                            key: ValueKey<String>(
                                              '${row.planetName}-$languageCode-'
                                              '${snapshot.moment.millisecondsSinceEpoch}',
                                            ),
                                            initial: row,
                                            place: snapshot.place,
                                            stampFormat: _stampFormat,
                                            vakramAccent: _vakramAccent,
                                          ),
                                        ),
                                    ],
                                  )
                                else
                                  for (final row in snapshot.rows) ...[
                                    _TransitPlanetCard(
                                      key: ValueKey<String>(
                                        '${row.planetName}-$languageCode-'
                                        '${snapshot.moment.millisecondsSinceEpoch}',
                                      ),
                                      initial: row,
                                      place: snapshot.place,
                                      stampFormat: _stampFormat,
                                      vakramAccent: _vakramAccent,
                                    ),
                                    const SizedBox(height: AlpFormLayout.fieldGap),
                                  ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TransitPlanetCard extends ConsumerStatefulWidget {
  const _TransitPlanetCard({
    required this.initial,
    required this.place,
    required this.stampFormat,
    required this.vakramAccent,
    super.key,
  });

  final PlanetRasiTransit initial;
  final EphemerisBirthInput place;
  final DateFormat stampFormat;
  final Color vakramAccent;

  @override
  ConsumerState<_TransitPlanetCard> createState() => _TransitPlanetCardState();
}

class _TransitPlanetCardState extends ConsumerState<_TransitPlanetCard> {
  late PlanetRasiTransit _view;
  late final PlanetRasiTransit _current;
  var _offset = 0;
  var _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _view = widget.initial;
    _current = widget.initial;
  }

  String _periodLabel(bool isEnglish) {
    if (_offset == 0) {
      return isEnglish ? 'Current' : 'தற்போது';
    }
    if (_offset == -1) {
      return isEnglish ? 'Previous' : 'முந்தைய';
    }
    if (_offset == 1) {
      return isEnglish ? 'Next' : 'அடுத்த';
    }
    if (_offset < 0) {
      return isEnglish ? 'Previous ×${-_offset}' : 'முந்தைய ×${-_offset}';
    }
    return isEnglish ? 'Next ×$_offset' : 'அடுத்த ×$_offset';
  }

  Future<void> _loadAdjacent({required bool next}) async {
    if (_loading) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    HapticFeedback.selectionClick();

    try {
      final service = ref.read(planetRasiTransitServiceProvider);
      final sample = next
          ? _view.end.add(const Duration(minutes: 1))
          : _view.start.subtract(const Duration(minutes: 1));
      final loaded = await service.currentTransitForPlanet(
        planetName: _view.planetName,
        moment: sample,
        place: widget.place,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _view = loaded;
        _offset += next ? 1 : -1;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = '$error';
      });
    }
  }

  void _jumpToCurrent() {
    if (_offset == 0 || _loading) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _view = _current;
      _offset = 0;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Always read live language (Preferences → appLanguageNotifier).
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final planet = AstrologyDisplayMapper.planet(
          _view.planetName,
          isEnglish: isEnglish,
        );
        final sign = AstrologyDisplayMapper.sign(
          _view.signName,
          isEnglish: isEnglish,
        );
        final isCurrent = _offset == 0;
        final showVakram = _view.supportsVakram;
        final aarambam = isEnglish ? 'Aarambam' : 'ஆரம்பம்';
        final mudivu = isEnglish ? 'Mudivu' : 'முடிவு';
        final rasi = isEnglish ? 'Rasi' : 'ராசி';
        final vakram = isEnglish ? 'Vakram' : 'வக்ரம்';

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
            ),
            boxShadow: AlpBrandColors.homeCardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PlanetNavBar(
                planetName: planet,
                periodLabel: _periodLabel(isEnglish),
                isCurrent: isCurrent,
                isEnglish: isEnglish,
                loading: _loading,
                onPrevious: () => _loadAdjacent(next: false),
                onNext: () => _loadAdjacent(next: true),
                onCurrent: _jumpToCurrent,
              ),
              Stack(
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _loading ? 0.45 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionHeader(title: rasi, isEnglish: isEnglish),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                sign,
                                style: AlpTypography.forLanguage(
                                  isEnglish: isEnglish,
                                ).copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AlpBrandColors.homeGold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _StampLine(
                                label: aarambam,
                                value: widget.stampFormat.format(_view.start),
                                isEnglish: isEnglish,
                              ),
                              if (showVakram &&
                                  _view.leaveToPreviousAsRetro != null) ...[
                                const SizedBox(height: 4),
                                _StampLine(
                                  label: 'To previous sign as retro',
                                  value: widget.stampFormat
                                      .format(_view.leaveToPreviousAsRetro!),
                                  isEnglish: isEnglish,
                                ),
                              ],
                              if (showVakram &&
                                  _view.reEntry != null &&
                                  _view.reEntry != _view.start) ...[
                                const SizedBox(height: 4),
                                _StampLine(
                                  label: isEnglish ? 'Re-Entry' : 'மறுநுழைவு',
                                  value: widget.stampFormat
                                      .format(_view.reEntry!),
                                  isEnglish: isEnglish,
                                ),
                              ],
                              const SizedBox(height: 4),
                              _StampLine(
                                label: mudivu,
                                value: widget.stampFormat.format(_view.end),
                                isEnglish: isEnglish,
                              ),
                            ],
                          ),
                        ),
                        if (showVakram) ...[
                          _SectionHeader(
                            title: vakram,
                            isEnglish: isEnglish,
                            accent: widget.vakramAccent,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                            child: _view.vakramPeriods.isEmpty
                                ? Text(
                                    'No Vakram inside this sign period',
                                    style: AlpTypography.forLanguage(
                                      isEnglish: isEnglish,
                                    ).copyWith(
                                      fontSize: 12,
                                      color: AlpBrandColors.textSecondary,
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var i = 0;
                                          i < _view.vakramPeriods.length;
                                          i++) ...[
                                        if (i > 0) const SizedBox(height: 8),
                                        _StampLine(
                                          label: aarambam,
                                          value: widget.stampFormat.format(
                                            _view.vakramPeriods[i].start,
                                          ),
                                          isEnglish: isEnglish,
                                          accent: widget.vakramAccent,
                                        ),
                                        const SizedBox(height: 4),
                                        _StampLine(
                                          label: mudivu,
                                          value: widget.stampFormat.format(
                                            _view.vakramPeriods[i].end,
                                          ),
                                          isEnglish: isEnglish,
                                          accent: widget.vakramAccent,
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                          _SectionHeader(
                            title: 'Sthambana',
                            isEnglish: isEnglish,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                            child: _view.sthambanaPeriods.isEmpty
                                ? Text(
                                    '----',
                                    style: AlpTypography.forLanguage(
                                      isEnglish: isEnglish,
                                    ).copyWith(
                                      fontSize: 12,
                                      color: AlpBrandColors.textSecondary,
                                    ),
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (var i = 0;
                                          i < _view.sthambanaPeriods.length;
                                          i++) ...[
                                        if (i > 0) const SizedBox(height: 8),
                                        _StampLine(
                                          label: _view.sthambanaPeriods[i]
                                                  .directToRetro
                                              ? 'Direct to Retro Start'
                                              : 'Retro to Direct Start',
                                          value: widget.stampFormat.format(
                                            _view.sthambanaPeriods[i].start,
                                          ),
                                          isEnglish: isEnglish,
                                        ),
                                        const SizedBox(height: 4),
                                        _StampLine(
                                          label: _view.sthambanaPeriods[i]
                                                  .directToRetro
                                              ? 'Direct to Retro End'
                                              : 'Retro to Direct End',
                                          value: widget.stampFormat.format(
                                            _view.sthambanaPeriods[i].end,
                                          ),
                                          isEnglish: isEnglish,
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                        ] else
                          const SizedBox(height: 4),
                      ],
                    ),
                  ),
                  if (_loading)
                    const Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AlpBrandColors.homeGold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Text(
                    'Could not load that period.',
                    style: AlpTypography.forLanguage(isEnglish: isEnglish)
                        .copyWith(
                      fontSize: 12,
                      color: const Color(0xFFB71C1C),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PlanetNavBar extends StatelessWidget {
  const _PlanetNavBar({
    required this.planetName,
    required this.periodLabel,
    required this.isCurrent,
    required this.isEnglish,
    required this.loading,
    required this.onPrevious,
    required this.onNext,
    required this.onCurrent,
  });

  final String planetName;
  final String periodLabel;
  final bool isCurrent;
  final bool isEnglish;
  final bool loading;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCurrent;

  @override
  Widget build(BuildContext context) {
    final previous = isEnglish ? 'Previous' : 'முந்தைய';
    final next = isEnglish ? 'Next' : 'அடுத்த';
    final tapCurrent = isEnglish ? 'tap current' : 'தற்போதுக்கு செல்ல';

    return Row(
      children: [
        Expanded(
          child: _NavSegment(
            label: previous,
            isEnglish: isEnglish,
            enabled: !loading,
            onTap: onPrevious,
          ),
        ),
        Expanded(
          flex: 2,
          child: Material(
            color: AlpBrandColors.homeGold,
            child: InkWell(
              onTap: isCurrent || loading ? null : onCurrent,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  children: [
                    Text(
                      planetName,
                      textAlign: TextAlign.center,
                      style: AlpTypography.forLanguage(isEnglish: isEnglish)
                          .copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      isCurrent ? periodLabel : '$periodLabel · $tapCurrent',
                      textAlign: TextAlign.center,
                      style: AlpTypography.forLanguage(isEnglish: isEnglish)
                          .copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: _NavSegment(
            label: next,
            isEnglish: isEnglish,
            enabled: !loading,
            onTap: onNext,
          ),
        ),
      ],
    );
  }
}

class _NavSegment extends StatelessWidget {
  const _NavSegment({
    required this.label,
    required this.isEnglish,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isEnglish;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AlpBrandColors.homeGoldLight,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.isEnglish,
    this.accent,
  });

  final String title;
  final bool isEnglish;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: accent == null
          ? AlpBrandColors.homeGoldBorder.withValues(alpha: 0.55)
          : accent!.withValues(alpha: 0.18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        title,
        style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: accent ?? AlpBrandColors.homeGold,
        ),
      ),
    );
  }
}

class _StampLine extends StatelessWidget {
  const _StampLine({
    required this.label,
    required this.value,
    required this.isEnglish,
    this.accent,
  });

  final String label;
  final String value;
  final bool isEnglish;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final labelColor = accent ?? AlpBrandColors.textSecondary;
    final valueColor = accent ?? AlpBrandColors.textPrimary;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AlpTypography.tabular(
              isEnglish: isEnglish,
              textStyle: AlpTypography.forLanguage(isEnglish: isEnglish)
                  .copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
