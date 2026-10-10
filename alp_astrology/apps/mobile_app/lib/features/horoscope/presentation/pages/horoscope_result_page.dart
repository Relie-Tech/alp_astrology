import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../../../../shared/widgets/alp_page_shell.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../shared/widgets/paid_feature_gate_page.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../providers/engine_provider.dart';
import 'alp_dasha_page.dart';
import '../screens/dasha_hierarchy_tab.dart';
import '../screens/horoscope_result_screen.dart';
import '../screens/horoscope_arp_tab.dart';
import '../screens/horoscope_ab_tab.dart';
import '../screens/horoscope_rule1_tab.dart';
import '../screens/horoscope_rule2_tab.dart';
import '../screens/horoscope_rule3_tab.dart';
import '../screens/horoscope_rule4_tab.dart';
import '../screens/horoscope_rule5_tab.dart';
import '../screens/horoscope_notes_tab.dart';
import '../services/horoscope_share_service.dart';
import '../services/horoscope_pdf_service.dart';
import '../widgets/horoscope_charts_summary_strip.dart';
import '../widgets/horoscope_alp_navigation_strip.dart';
import '../widgets/horoscope_result_toolbar.dart';
import '../../../panchangam/presentation/widgets/tabs/horoscope_panchangam_tab.dart';

/// Horoscope result screen driven by the injected calculation pipeline.
class HoroscopeResultPage extends ConsumerStatefulWidget {
  const HoroscopeResultPage({
    required this.birthDetails,
    super.key,
  });

  final BirthDetails birthDetails;

  @override
  ConsumerState<HoroscopeResultPage> createState() =>
      _HoroscopeResultPageState();
}

class _HoroscopeResultPageState extends ConsumerState<HoroscopeResultPage> {
  final GlobalKey<_HoroscopeResultBodyState> _bodyKey =
      GlobalKey<_HoroscopeResultBodyState>();
  late BirthDetails _birthDetails;

  @override
  void initState() {
    super.initState();
    _birthDetails = widget.birthDetails;
  }

  @override
  void didUpdateWidget(covariant HoroscopeResultPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birthDetails != widget.birthDetails) {
      _birthDetails = widget.birthDetails;
    }
  }

  void _applyBirthTimeCorrection(DateTime correctedTime) {
    final next = _birthDetails.withBirthTime(correctedTime);
    if (next == _birthDetails) {
      return;
    }
    setState(() {
      _birthDetails = next;
    });
  }

  Future<void> _openBirthTimeUnlockGate({required bool isEnglish}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PaidFeatureGatePage(
          titleEnglish: 'Birth time correction',
          titleTamil: 'பிறப்பு நேர திருத்தம்',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultAsync = ref.watch(horoscopeResultProvider(_birthDetails));

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return ValueListenableBuilder<bool>(
          valueListenable: isPaidVersionNotifier,
          builder: (context, isPaid, _) {
            final canShare = isPaid && resultAsync.hasValue;

            return AlpPageShell(
              child: Scaffold(
                backgroundColor: AlpBrandColors.homeCream,
                appBar: AlpGradientAppBar(
                  title: isEnglish ? 'ALP Ephemeris Result' : 'ஜாதக முடிவு',
                  showShare: canShare,
                  showPrint: canShare,
                  onShare: canShare
                      ? () => _bodyKey.currentState?.shareKundaliReport()
                      : null,
                  onPrint: canShare
                      ? () => _bodyKey.currentState?.printKundaliReport()
                      : null,
                ),
                body: AlpResponsiveScreen(
                  top: false,
                  child: Stack(
                    children: [
                      const AlpScreenWatermark(),
                      resultAsync.when(
                        loading: () => Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(
                                color: AlpBrandColors.homeGold,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isEnglish
                                    ? 'Calculating ephemeris…'
                                    : 'ஜாதகம் கணக்கிடப்படுகிறது…',
                                style: context.alpFont(TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AlpBrandColors.textSecondary,
                                )),
                              ),
                            ],
                          ),
                        ),
                        error: (error, _) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              isEnglish
                                  ? 'Unable to calculate horoscope: $error'
                                  : 'ஜாதகம் கணக்கிட முடியவில்லை: $error',
                              textAlign: TextAlign.center,
                              style: context.alpFont(TextStyle(
                                color: AlpBrandColors.textSecondary,
                              )),
                            ),
                          ),
                        ),
                        data: (result) => _HoroscopeResultBody(
                          key: _bodyKey,
                          result: result,
                          isEnglish: isEnglish,
                          birthDetails: _birthDetails,
                          isPaid: isPaid,
                          onBirthTimeChanged: _applyBirthTimeCorrection,
                          onBirthTimeCorrectionLocked: isPaid
                              ? null
                              : () => _openBirthTimeUnlockGate(
                                    isEnglish: isEnglish,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HoroscopeResultBody extends ConsumerStatefulWidget {
  const _HoroscopeResultBody({
    required this.result,
    required this.isEnglish,
    required this.birthDetails,
    required this.isPaid,
    required this.onBirthTimeChanged,
    this.onBirthTimeCorrectionLocked,
    super.key,
  });

  final HoroscopeResult result;
  final bool isEnglish;
  final BirthDetails birthDetails;
  final bool isPaid;
  final ValueChanged<DateTime> onBirthTimeChanged;
  final VoidCallback? onBirthTimeCorrectionLocked;

  @override
  ConsumerState<_HoroscopeResultBody> createState() =>
      _HoroscopeResultBodyState();
}

class _HoroscopeResultBodyState extends ConsumerState<_HoroscopeResultBody>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late final ScrollController _chartsScrollController = ScrollController();
  late final ValueNotifier<DateTime> _navEventMoment;
  late final ValueNotifier<DateTime> _contentEventMoment;
  Timer? _contentDebounce;
  HoroscopeResult? _cachedEventResult;

  static const _freeTabCount = 3;
  static const _premiumTabCount = 8;
  static const _paidTabCount = _freeTabCount + _premiumTabCount;
  static const _contentDebounceDuration = Duration(milliseconds: 120);

  int get _tabCount {
    final baseCount = widget.isPaid ? _paidTabCount : _freeTabCount;
    if (!mounted) return baseCount;
    try {
      final isWideStudio = AlpResponsive.isWideStudio(context);
      return isWideStudio ? baseCount - 1 : baseCount;
    } catch (_) {
      return baseCount;
    }
  }

  @override
  void initState() {
    super.initState();
    final initial = _clampEventMoment(DateTime.now());
    _navEventMoment = ValueNotifier(initial);
    _contentEventMoment = ValueNotifier(initial);
    _contentEventMoment.addListener(_onContentEventTick);
    _cachedEventResult = widget.result;
    _tabController = _createTabController();
  }

  void _onContentEventTick() {
    if (mounted) {
      setState(() {});
    }
  }

  TabController _createTabController({int initialIndex = 0}) {
    final length = _tabCount;
    final controller = TabController(
      length: length,
      vsync: this,
      initialIndex: initialIndex.clamp(0, length - 1),
    );
    controller.addListener(_onTabControllerTick);
    return controller;
  }

  void _onTabControllerTick() {
    if (_tabController.indexIsChanging) {
      HapticFeedback.selectionClick();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _syncTabControllerIfNeeded() {
    final expected = _tabCount;
    if (_tabController.length == expected) {
      return;
    }
    final previousIndex = _tabController.index;
    _tabController.removeListener(_onTabControllerTick);
    _tabController.dispose();
    _tabController = _createTabController(initialIndex: previousIndex);
  }

  static const _dashaTabIndex = 2;

  void _openDashaTab() {
    _tabController.animateTo(_dashaTabIndex);
  }

  void _openAlpDashaPage(HoroscopeResult result, DateTime eventMoment) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => AlpDashaPage(
          birthDetails: widget.birthDetails,
          result: result,
          eventMoment: eventMoment,
        ),
      ),
    );
  }

  void _applyEventResult(HoroscopeResult value) {
    _cachedEventResult = value;
  }

  DateTime _clampEventMoment(DateTime moment) {
    final birth = widget.birthDetails.dateTimeOfBirth;
    return moment.isBefore(birth) ? birth : moment;
  }

  void _onEventMomentChanged(DateTime moment) {
    final clamped = _clampEventMoment(moment);
    if (clamped.millisecondsSinceEpoch ==
        _navEventMoment.value.millisecondsSinceEpoch) {
      return;
    }
    // Toolbar + ALP arrows update immediately.
    _navEventMoment.value = clamped;
    // Heavy chart / rule / dasha tabs update after a short debounce.
    _contentDebounce?.cancel();
    _contentDebounce = Timer(_contentDebounceDuration, () {
      if (!mounted) {
        return;
      }
      _contentEventMoment.value = clamped;
    });
  }

  @override
  void didUpdateWidget(covariant _HoroscopeResultBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.birthDetails != widget.birthDetails ||
        oldWidget.result != widget.result) {
      _cachedEventResult = widget.result;
      final clamped = _clampEventMoment(_navEventMoment.value);
      _navEventMoment.value = clamped;
      _contentEventMoment.value = clamped;
    }
    _syncTabControllerIfNeeded();
  }

  @override
  void dispose() {
    _contentDebounce?.cancel();
    _contentEventMoment.removeListener(_onContentEventTick);
    _navEventMoment.dispose();
    _contentEventMoment.dispose();
    _chartsScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> shareKundaliReport() async {
    final result = _cachedEventResult ?? widget.result;
    await HoroscopeShareService.shareKundaliReport(
      context: context,
      result: result,
      birthDetails: widget.birthDetails,
      eventMoment: _contentEventMoment.value,
      isEnglish: widget.isEnglish,
      showRasiPlanetDegrees: widget.isPaid,
      showAlpDurationRanges: widget.isPaid,
    );
  }

  Future<void> printKundaliReport() async {
    final result = _cachedEventResult ?? widget.result;
    await HoroscopePdfService.printKundaliReport(
      context: context,
      result: result,
      birthDetails: widget.birthDetails,
      eventMoment: _contentEventMoment.value,
      isEnglish: widget.isEnglish,
      showRasiPlanetDegrees: widget.isPaid,
      showAlpDurationRanges: widget.isPaid,
    );
  }

  Widget _tabAt({
    required int index,
    required HoroscopeResult result,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool isPaid,
  }) {
    switch (index) {
      case 0:
        return _ChartsTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
          showRasiPlanetDegrees: isPaid,
          showAlpDurationRanges: isPaid,
          useDesktopRasiChart: true,
          scrollController: _chartsScrollController,
          onDashaTap: _openDashaTab,
          onAlpDashaTap: () => _openAlpDashaPage(result, eventMoment),
        );
      case 1:
        return HoroscopePanchangamTab(
          birthDetails: widget.birthDetails,
          isEnglish: isEnglish,
          referenceMoment: widget.birthDetails.dateTimeOfBirth,
        );
      case 2:
        return DashaHierarchyTab(result: result);
      case 3:
        return HoroscopeRule1Tab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 4:
        return HoroscopeRule2Tab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 5:
        return HoroscopeRule3Tab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 6:
        return HoroscopeRule4Tab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 7:
        return HoroscopeRule5Tab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 8:
        return HoroscopeAbTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 9:
        return HoroscopeArpTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 10:
        return HoroscopeNotesTab(
          birthDetails: widget.birthDetails,
          isEnglish: isEnglish,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncTabControllerIfNeeded();
    final isEnglish = widget.isEnglish;
    final isPaid = widget.isPaid;
    final contentMoment = _contentEventMoment.value;
    final eventQuery = HoroscopeEventQuery(
      base: widget.birthDetails,
      eventMoment: contentMoment,
    );
    final eventResultAsync = ref.watch(horoscopeEventResultProvider(eventQuery));
    ref.listen<AsyncValue<HoroscopeResult>>(
      horoscopeEventResultProvider(eventQuery),
      (previous, next) {
        next.whenData(_applyEventResult);
      },
    );
    final result = eventResultAsync.when(
      data: (value) => value,
      loading: () => _cachedEventResult ?? widget.result,
      error: (_, __) => _cachedEventResult ?? widget.result,
    );

    var tabs = <Tab>[
      Tab(text: isEnglish ? 'Kundali' : 'குண்டலி'),
      Tab(text: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்'),
      Tab(text: isEnglish ? 'Dasha' : 'தசா'),
      if (isPaid) ...[
        for (var i = 1; i <= 5; i++) Tab(text: 'Rule$i'),
        const Tab(text: 'AB'),
        const Tab(text: 'ARP'),
        Tab(text: isEnglish ? 'Notes' : 'குறிப்பு'),
      ],
    ];

    final isWideStudio = AlpResponsive.isWideStudio(context);

    if (isWideStudio) {
      tabs = tabs.sublist(1);
    }

    final index = _tabController.index.clamp(0, _tabCount - 1);

    final toolbarAndNav = ValueListenableBuilder<DateTime>(
      valueListenable: _navEventMoment,
      builder: (context, navMoment, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AlpResponsive.pageHorizontalPadding(context),
                8,
                AlpResponsive.pageHorizontalPadding(context),
                6,
              ),
              child: HoroscopeResultToolbar(
                birthDetails: widget.birthDetails,
                eventMoment: navMoment,
                isEnglish: isEnglish,
                canCorrectBirthTime: widget.isPaid,
                onBirthTimeChanged: widget.onBirthTimeChanged,
                onBirthTimeCorrectionLocked: widget.onBirthTimeCorrectionLocked,
                onEventChanged: _onEventMomentChanged,
              ),
            ),
            HoroscopeAlpNavigationStrip(
              result: widget.result,
              birthDetails: widget.birthDetails,
              eventMoment: navMoment,
              isEnglish: isEnglish,
              onEventChanged: _onEventMomentChanged,
            ),
          ],
        );
      },
    );

    final tabBarContainer = Container(
      margin: EdgeInsets.symmetric(
        horizontal: isWideStudio ? 0 : AlpFormLayout.pageH,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          gradient: AlpBrandColors.homeGoldGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorPadding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 6,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AlpBrandColors.textSecondary,
        labelStyle: context.alpFont(const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        )),
        unselectedLabelStyle: context.alpFont(const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        )),
        tabs: tabs,
      ),
    );

    if (isWideStudio) {
      // In Wide Studio mode, left pane displays the South Indian chart permanently.
      // Right pane displays the selected analytical tab.
      final rightIndex = index + 1;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toolbarAndNav,
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AlpResponsive.pageHorizontalPadding(context) * 0.75,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Studio Pane: South Indian Chart & Coordinates
                  Expanded(
                    flex: 11,
                    child: _ChartsTab(
                      result: result,
                      birthDetails: widget.birthDetails,
                      eventMoment: contentMoment,
                      isEnglish: isEnglish,
                      showRasiPlanetDegrees: isPaid,
                      showAlpDurationRanges: isPaid,
                      useDesktopRasiChart: true,
                      scrollController: _chartsScrollController,
                      onDashaTap: _openDashaTab,
                      onAlpDashaTap: () =>
                          _openAlpDashaPage(result, contentMoment),
                    ),
                  ),
                  const SizedBox(width: 18),
                  // Right Studio Pane: Dasha, Panchangam, Rules 1-5 Matrix
                  Expanded(
                    flex: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        tabBarContainer,
                        const SizedBox(height: 8),
                        Expanded(
                          child: KeyedSubtree(
                            key: ValueKey<String>(
                              '$rightIndex-${contentMoment.millisecondsSinceEpoch}',
                            ),
                            child: _tabAt(
                              index: rightIndex,
                              result: result,
                              eventMoment: contentMoment,
                              isEnglish: isEnglish,
                              isPaid: isPaid,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Default Mobile Viewport Layout
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbarAndNav,
        tabBarContainer,
        Expanded(
          child: KeyedSubtree(
            key: ValueKey<String>(
              '$index-${contentMoment.millisecondsSinceEpoch}',
            ),
            child: _tabAt(
              index: index,
              result: result,
              eventMoment: contentMoment,
              isEnglish: isEnglish,
              isPaid: isPaid,
            ),
          ),
        ),
      ],
    );
  }
}


class _ChartsTab extends StatelessWidget {
  const _ChartsTab({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    required this.showRasiPlanetDegrees,
    this.showAlpDurationRanges = true,
    this.useDesktopRasiChart = false,
    this.scrollController,
    this.onDashaTap,
    this.onAlpDashaTap,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool showRasiPlanetDegrees;
  final bool showAlpDurationRanges;
  final bool useDesktopRasiChart;
  final ScrollController? scrollController;
  final VoidCallback? onDashaTap;
  final VoidCallback? onAlpDashaTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        AlpResponsive.pageHorizontalPadding(context),
        4,
        AlpResponsive.pageHorizontalPadding(context),
        AlpFormLayout.sectionGap,
      ),
      children: [
        HoroscopeChartsSummaryStrip(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
            ),
            boxShadow: AlpBrandColors.homeCardShadow,
          ),
          padding: EdgeInsets.fromLTRB(
            useDesktopRasiChart ? 0 : 6,
            useDesktopRasiChart ? 0 : 10,
            useDesktopRasiChart ? 0 : 6,
            useDesktopRasiChart ? 0 : 12,
          ),
          child: HoroscopeChartSection(
            result: result,
            birthDetails: birthDetails,
            eventMoment: eventMoment,
            showRasiPlanetDegrees: showRasiPlanetDegrees,
            showAlpDurationRanges: showAlpDurationRanges,
            useDesktopRasiChart: useDesktopRasiChart,
            onDashaTap: onDashaTap,
            onAlpDashaTap: onAlpDashaTap,
          ),
        ),
      ],
    );
  }
}
