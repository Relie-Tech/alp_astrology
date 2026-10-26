import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../../../../shared/widgets/alp_smooth_tab_switcher.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../horoscope/domain/entities/birth_details.dart';
import '../../../horoscope/domain/entities/horoscope_result.dart';
import '../../../horoscope/presentation/screens/horoscope_notes_tab.dart';
import '../../../horoscope/presentation/screens/horoscope_result_screen.dart';
import '../../../horoscope/presentation/widgets/horoscope_alp_boundary_section.dart';
import '../../../horoscope/presentation/widgets/horoscope_alp_navigation_strip.dart';
import '../../../horoscope/presentation/widgets/horoscope_charts_summary_strip.dart';
import '../../../horoscope/presentation/widgets/horoscope_result_toolbar.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../panchangam/presentation/widgets/tabs/horoscope_panchangam_tab.dart';
import '../../domain/prasannam_query.dart';
import '../providers/prasannam_result_provider.dart';

/// Prasannam result — jadhagam-style tabs without Rule 1–5.
class PrasannamResultPage extends ConsumerWidget {
  const PrasannamResultPage({
    required this.query,
    super.key,
  });

  final PrasannamQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(prasannamResultProvider(query));

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return ValueListenableBuilder<bool>(
          valueListenable: isPaidVersionNotifier,
          builder: (context, isPaid, _) {
            return Scaffold(
              backgroundColor: AlpBrandColors.homeCream,
              appBar: AlpGradientAppBar(
                title: isEnglish ? 'Horary Result' : 'பிரசன்னம் முடிவு',
              ),
              body: AlpResponsiveScreen(
                top: false,
                child: Stack(
                  children: [
                    const AlpScreenWatermark(),
                    async.when(
                      loading: () => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                              color: AlpBrandColors.homeGold,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isEnglish
                                  ? 'Calculating Prasannam…'
                                  : 'பிரசன்னம் கணக்கிடப்படுகிறது…',
                              style: AlpTypography.forLanguage(
                                isEnglish: isEnglish,
                              ),
                            ),
                          ],
                        ),
                      ),
                      error: (error, _) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            isEnglish
                                ? 'Unable to calculate: $error'
                                : 'கணக்கிட முடியவில்லை: $error',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      data: (bundle) => _PrasannamResultBody(
                        bundle: bundle,
                        birthDetails: query.toBirthDetails(),
                        isEnglish: isEnglish,
                        isPaid: isPaid,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _PrasannamResultBody extends StatefulWidget {
  const _PrasannamResultBody({
    required this.bundle,
    required this.birthDetails,
    required this.isEnglish,
    required this.isPaid,
  });

  final PrasannamResultBundle bundle;
  final BirthDetails birthDetails;
  final bool isEnglish;
  final bool isPaid;

  @override
  State<_PrasannamResultBody> createState() => _PrasannamResultBodyState();
}

class _PrasannamResultBodyState extends State<_PrasannamResultBody>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _chartsScrollController = ScrollController();
  late DateTime _eventMoment;

  int get _tabCount => widget.isPaid ? 3 : 2;

  double? get _prasannamBirthLongitude =>
      widget.bundle.prasannam.lagnamResult.longitude;

  double? get _alpLongitudeAtEvent {
    final birthLon = _prasannamBirthLongitude;
    if (birthLon == null) {
      return null;
    }
    return AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLon,
      birthDateTime: widget.birthDetails.dateTimeOfBirth,
      moment: _eventMoment,
    );
  }

  void _onTabTick() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabCount, vsync: this);
    _tabController.addListener(_onTabTick);
    _eventMoment = widget.bundle.query.queryMoment;
  }

  @override
  void didUpdateWidget(covariant _PrasannamResultBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bundle.query.queryMoment != widget.bundle.query.queryMoment) {
      _eventMoment = widget.bundle.query.queryMoment;
    }
    if (oldWidget.isPaid != widget.isPaid) {
      final previous = _tabController.index;
      _tabController.removeListener(_onTabTick);
      _tabController.dispose();
      _tabController = TabController(
        length: _tabCount,
        vsync: this,
        initialIndex: previous.clamp(0, _tabCount - 1),
      );
      _tabController.addListener(_onTabTick);
    }
  }

  @override
  void dispose() {
    _chartsScrollController.dispose();
    _tabController.removeListener(_onTabTick);
    _tabController.dispose();
    super.dispose();
  }

  void _onEventChanged(DateTime moment) {
    final birth = widget.birthDetails.dateTimeOfBirth;
    final clamped = moment.isBefore(birth) ? birth : moment;
    if (clamped.millisecondsSinceEpoch ==
        _eventMoment.millisecondsSinceEpoch) {
      return;
    }
    setState(() => _eventMoment = clamped);
  }

  Widget _tabAt(int index) {
    final birthDetails = widget.birthDetails;
    final isEnglish = widget.isEnglish;

    switch (index) {
      case 0:
        return _KundaliTab(
          chartResult: widget.bundle.current,
          alpResult: widget.bundle.prasannam,
          birthDetails: birthDetails,
          eventMoment: _eventMoment,
          isEnglish: isEnglish,
          isPaid: widget.isPaid,
          scrollController: _chartsScrollController,
          alpLongitude: _alpLongitudeAtEvent,
        );
      case 1:
        return HoroscopePanchangamTab(
          birthDetails: birthDetails,
          isEnglish: isEnglish,
          referenceMoment: _eventMoment,
        );
      case 2:
        return HoroscopeNotesTab(
          birthDetails: birthDetails,
          isEnglish: isEnglish,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = widget.isEnglish;
    final isPaid = widget.isPaid;
    final birthDetails = widget.birthDetails;
    final isWideStudio = AlpResponsive.isWideStudio(context);

    final tabs = <Tab>[
      Tab(text: isEnglish ? 'Kundali' : 'குண்டலி'),
      Tab(text: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்'),
      if (isPaid) Tab(text: isEnglish ? 'Notes' : 'குறிப்பு'),
    ];

    final headerSection = Column(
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
            birthDetails: birthDetails,
            eventMoment: _eventMoment,
            isEnglish: isEnglish,
            onEventChanged: _onEventChanged,
          ),
        ),
        HoroscopeAlpNavigationStrip(
          result: widget.bundle.prasannam,
          birthDetails: birthDetails,
          eventMoment: _eventMoment,
          isEnglish: isEnglish,
          onEventChanged: _onEventChanged,
        ),
      ],
    );

    if (isWideStudio) {
      final currentIndex = _tabController.index.clamp(0, _tabCount - 1);
      final rightIndex = (currentIndex == 0) ? 1 : currentIndex;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headerSection,
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AlpResponsive.pageHorizontalPadding(context) * 0.75,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Studio Pane: Kundali Chart & Coordinates
                  Expanded(
                    flex: 11,
                    child: _tabAt(0),
                  ),
                  const SizedBox(width: 18),
                  // Right Studio Pane: Secondary Tabs (Panchangam, Notes)
                  Expanded(
                    flex: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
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
                            tabs: tabs,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: AlpSmoothTabSwitcher(
                            currentIndex: rightIndex,
                            child: _tabAt(rightIndex),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        headerSection,
        Material(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            labelColor: AlpBrandColors.homeGold,
            unselectedLabelColor: AlpBrandColors.textSecondary,
            indicatorColor: AlpBrandColors.homeGold,
            tabs: tabs,
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              for (var i = 0; i < tabs.length; i++) _tabAt(i),
            ],
          ),
        ),
      ],
    );
  }
}

class _KundaliTab extends StatelessWidget {
  const _KundaliTab({
    required this.chartResult,
    required this.alpResult,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    required this.isPaid,
    required this.scrollController,
    required this.alpLongitude,
  });

  final HoroscopeResult chartResult;
  final HoroscopeResult alpResult;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final bool isPaid;
  final ScrollController scrollController;
  final double? alpLongitude;

  @override
  Widget build(BuildContext context) {
    final hPad = AlpResponsive.pageHorizontalPadding(context);

    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
      children: [
        HoroscopeChartsSummaryStrip(
          result: chartResult,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
        ),
        HoroscopeAlpBoundarySection(
          result: alpResult,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
          showDurationRanges: isPaid,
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
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
          child: HoroscopeChartSection(
            result: chartResult,
            birthDetails: birthDetails,
            eventMoment: eventMoment,
            alpLongitude: alpLongitude,
            showRasiPlanetDegrees: true,
            useDesktopRasiChart: true,
            showAlpDurationRanges: isPaid,
          ),
        ),
      ],
    );
  }
}
