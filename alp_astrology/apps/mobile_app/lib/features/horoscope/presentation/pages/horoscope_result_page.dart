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
import '../../../../shared/widgets/alp_smooth_tab_switcher.dart';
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
import '../screens/horoscope_rule_charts_tab.dart';
import '../screens/horoscope_ab_tab.dart';
import '../screens/horoscope_arp_tab.dart';
import '../screens/horoscope_notes_tab.dart';
import '../screens/horoscope_gochara_tab.dart';
import '../services/horoscope_share_service.dart';
import '../services/horoscope_pdf_service.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../widgets/horoscope_charts_summary_strip.dart';
import '../widgets/horoscope_alp_navigation_strip.dart';
import '../widgets/horoscope_result_toolbar.dart';
import '../../../panchangam/presentation/widgets/tabs/horoscope_panchangam_tab.dart';
import '../../../panchangam/presentation/services/panchangam_share_service.dart';
import '../../../panchangam/presentation/mappers/panchangam_transit_mapper.dart';
import '../../../panchangam/presentation/providers/panchangam_day_provider.dart';
import '../../../panchangam/presentation/providers/panchangam_hora_provider.dart';
import '../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';

/// Horoscope result screen driven by the injected calculation pipeline.
class HoroscopeResultPage extends ConsumerStatefulWidget {
  const HoroscopeResultPage({
    required this.birthDetails,
    this.isDemoChart = false,
    super.key,
  });

  final BirthDetails birthDetails;
  final bool isDemoChart;

  @override
  ConsumerState<HoroscopeResultPage> createState() =>
      _HoroscopeResultPageState();
}

class _HoroscopeResultPageState extends ConsumerState<HoroscopeResultPage> {
  final GlobalKey<_HoroscopeResultBodyState> _bodyKey =
      GlobalKey<_HoroscopeResultBodyState>();
  late BirthDetails _birthDetails;
  DateTime? _persistedEventMoment;
  HoroscopeResult? _lastResult;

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
    if (_bodyKey.currentState != null) {
      _persistedEventMoment = _bodyKey.currentState!.currentNavEventMoment;
    }
    final next = _birthDetails.withBirthTime(correctedTime);
    if (next == _birthDetails) {
      return;
    }
    setState(() {
      _birthDetails = next;
    });
  }

  void _applyBirthDateCorrection(DateTime correctedDate) {
    if (_bodyKey.currentState != null) {
      _persistedEventMoment = _bodyKey.currentState!.currentNavEventMoment;
    }
    final next = _birthDetails.withBirthDate(correctedDate);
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
    if (resultAsync.hasValue) {
      _lastResult = resultAsync.value;
    }

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return ValueListenableBuilder<bool>(
          valueListenable: isPaidVersionNotifier,
          builder: (context, isPaid, _) {
            final effectiveIsPaid = isPaid || widget.isDemoChart;
            final canShare = _lastResult != null || resultAsync.hasValue;

            return AlpPageShell(
              child: Scaffold(
                backgroundColor: AlpBrandColors.homeCream,
                appBar: AlpGradientAppBar(
                  title: isEnglish ? 'ALP Ephemeris Result' : 'ஜாதக முடிவு',
                  showShare: canShare,
                  showPrint: canShare,
                  onShare: canShare
                      ? () => _bodyKey.currentState?.shareCurrentTabReport()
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
                      if (_lastResult == null && resultAsync.isLoading)
                        Center(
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
                        )
                      else if (_lastResult == null && resultAsync.hasError)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              isEnglish
                                  ? 'Unable to calculate horoscope: ${resultAsync.error}'
                                  : 'ஜாதகம் கணக்கிட முடியவில்லை: ${resultAsync.error}',
                              textAlign: TextAlign.center,
                              style: context.alpFont(TextStyle(
                                color: AlpBrandColors.textSecondary,
                              )),
                            ),
                          ),
                        )
                      else if (_lastResult != null)
                        _HoroscopeResultBody(
                          key: _bodyKey,
                          result: _lastResult!,
                          isEnglish: isEnglish,
                          birthDetails: _birthDetails,
                          isPaid: effectiveIsPaid,
                          isDemoChart: widget.isDemoChart,
                          initialEventMoment: _persistedEventMoment,
                          onEventMomentChanged: (dt) => _persistedEventMoment = dt,
                          onBirthTimeChanged: _applyBirthTimeCorrection,
                          onBirthDateChanged: _applyBirthDateCorrection,
                          onBirthTimeCorrectionLocked: effectiveIsPaid
                              ? null
                              : () => _openBirthTimeUnlockGate(
                                    isEnglish: isEnglish,
                                  ),
                        ),
                      if (resultAsync.isLoading && _lastResult != null)
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(
                            minHeight: 3,
                            color: AlpBrandColors.homeGold,
                            backgroundColor: Colors.transparent,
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
    this.isDemoChart = false,
    required this.onBirthTimeChanged,
    this.onBirthDateChanged,
    this.onBirthTimeCorrectionLocked,
    this.initialEventMoment,
    this.onEventMomentChanged,
    super.key,
  });

  final HoroscopeResult result;
  final bool isEnglish;
  final BirthDetails birthDetails;
  final bool isPaid;
  final bool isDemoChart;
  final ValueChanged<DateTime> onBirthTimeChanged;
  final ValueChanged<DateTime>? onBirthDateChanged;
  final VoidCallback? onBirthTimeCorrectionLocked;
  final DateTime? initialEventMoment;
  final ValueChanged<DateTime>? onEventMomentChanged;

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

  DateTime get currentNavEventMoment => _navEventMoment.value;

  static const _freeMobileTabCount = 3;
  static const _paidMobileTabCount = 8;
  static const _freeStudioTabCount = 2;
  static const _paidStudioTabCount = 7;
  static const _contentDebounceDuration = Duration(milliseconds: 120);

  int get _tabCount {
    if (!mounted) return widget.isPaid ? _paidMobileTabCount : _freeMobileTabCount;
    try {
      final isWideStudio = AlpResponsive.isWideStudio(context);
      if (isWideStudio) {
        return widget.isPaid ? _paidStudioTabCount : _freeStudioTabCount;
      }
      return widget.isPaid ? _paidMobileTabCount : _freeMobileTabCount;
    } catch (_) {
      return widget.isPaid ? _paidMobileTabCount : _freeMobileTabCount;
    }
  }

  @override
  void initState() {
    super.initState();
    final initial = _clampEventMoment(widget.initialEventMoment ?? DateTime.now());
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

  void _openDashaTab() {
    final isWide = AlpResponsive.isWideStudio(context);
    final target = isWide ? 0 : 1;
    _tabController.animateTo(target);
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
    widget.onEventMomentChanged?.call(clamped);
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

  Future<void> shareCurrentTabReport() async {
    final isWideStudio = AlpResponsive.isWideStudio(context);
    final activeIndex = _tabController.index;
    final isEn = appLanguageNotifier.value == 'en';

    // Mobile tabs: 0: Kundali, 1: Dasha, 2: Panchangam, 3: AB, 4: ARP, 5: Transit, 6: Rules, 7: Notes
    // Wide Studio tabs: 0: Dasha, 1: Panchangam, 2: AB, 3: ARP, 4: Transit, 5: Rules, 6: Notes
    final isPanchangam = isWideStudio ? activeIndex == 1 : activeIndex == 2;

    if (isPanchangam) {
      await _sharePanchangamTab(isEn: isEn);
      return;
    }

    // Default to Kundali report (PDF / Chart Image with Navamsa)
    await shareKundaliReport();
  }

  Future<void> _sharePanchangamTab({required bool isEn}) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          isEn ? 'Preparing share imageâ€¦' : 'à®ªà®•à®¿à®°à¯à®µà¯ à®ªà®Ÿà®®à¯ à®¤à®¯à®¾à®°à®¾à®•à®¿à®±à®¤à¯â€¦',
        ),
        duration: const Duration(seconds: 3),
      ),
    );

    try {
      final refMoment = widget.birthDetails.dateTimeOfBirth;
      final selectedDate = DateTime(
        refMoment.year,
        refMoment.month,
        refMoment.day,
      );
      final place =
          PanchangamTransitMapper.placeFromBirthDetails(widget.birthDetails);
      final timingsKey = panchangamTimingsKey(
        selectedDate: selectedDate,
        formula: horaFormulaNotifier.value,
        sunriseMethod: sunriseMethodNotifier.value,
        place: place,
      );
      final panchangamResult =
          await ref.read(panchangamDayProvider(timingsKey).future);

      if (!mounted) return;

      await PanchangamShareService.shareDayReport(
        context: context,
        result: panchangamResult,
        selectedDate: selectedDate,
        placeLabel: widget.birthDetails.city,
        isEnglish: isEn,
      );
    } catch (e) {
      if (mounted) {
        messenger?.hideCurrentSnackBar();
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              isEn
                  ? 'Unable to share Panchangam: $e'
                  : 'à®ªà®žà¯à®šà®¾à®™à¯à®•à®¤à¯à®¤à¯ˆ à®ªà®•à®¿à®° à®®à¯à®Ÿà®¿à®¯à®µà®¿à®²à¯à®²à¯ˆ: $e',
            ),
          ),
        );
      }
    }
  }

  Future<void> shareKundaliReport() async {
    final result = _cachedEventResult ?? widget.result;
    final isEn = appLanguageNotifier.value == 'en';

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  isEn ? 'Share Consultation Report' : 'ஜாதக அறிக்கையைப் பகிர்க',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AlpBrandColors.homeGoldLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf,
                    color: AlpBrandColors.homeGold,
                    size: 22,
                  ),
                ),
                title: Text(
                  isEn
                      ? 'High-Definition PDF Document (WhatsApp)'
                      : 'உயர் தெளிவுத்திறன் PDF அறிக்கை (வாட்ஸ்அப்)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  isEn
                      ? 'Complete A4 Consultation Kundali Report (PDF)'
                      : 'முழுமையான A4 ஜாதக அறிக்கை (PDF)',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        isEn
                            ? 'Preparing High-Definition PDF…'
                            : 'உயர் தெளிவுத்திறன் PDF அறிக்கை தயாராகிறது…',
                      ),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                  try {
                    await HoroscopePdfService.shareKundaliPdf(
                      context: context,
                      result: result,
                      birthDetails: widget.birthDetails,
                      eventMoment: _contentEventMoment.value,
                      isEnglish: isEn,
                      showRasiPlanetDegrees: widget.isPaid,
                      showAlpDurationRanges: widget.isPaid,
                    );
                  } catch (e) {
                    if (mounted) {
                      messenger.hideCurrentSnackBar();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            isEn
                                ? 'Unable to generate PDF report: $e'
                                : 'PDF அறிக்கை உருவாக்க முடியவில்லை: $e',
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.image_outlined,
                    color: Colors.purple.shade700,
                    size: 22,
                  ),
                ),
                title: Text(
                  isEn ? 'Kundali Chart Image (PNG)' : 'குண்டலி சக்கர படம் (PNG)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                subtitle: Text(
                  isEn
                      ? 'Quick visual chart snapshot'
                      : 'விரைவுப் பார்வைக்கான சக்கரப் படம்',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  try {
                    await HoroscopeShareService.shareKundaliReport(
                      context: context,
                      result: result,
                      birthDetails: widget.birthDetails,
                      eventMoment: _contentEventMoment.value,
                      isEnglish: isEn,
                      showRasiPlanetDegrees: widget.isPaid,
                      showAlpDurationRanges: widget.isPaid,
                    );
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEn
                                ? 'Unable to share chart image: $e'
                                : 'சக்கரப் படத்தை பகிர முடியவில்லை: $e',
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> printKundaliReport() async {
    final result = _cachedEventResult ?? widget.result;
    final isEn = appLanguageNotifier.value == 'en';
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isEn ? 'Preparing print report…' : 'அச்சு அறிக்கை தயாராகிறது…',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
    try {
      await HoroscopePdfService.printKundaliReport(
        context: context,
        result: result,
        birthDetails: widget.birthDetails,
        eventMoment: _contentEventMoment.value,
        isEnglish: isEn,
        showRasiPlanetDegrees: widget.isPaid,
        showAlpDurationRanges: widget.isPaid,
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              isEn ? 'Unable to print report: $e' : 'அறிக்கையை அச்சிட முடியவில்லை: $e',
            ),
          ),
        );
      }
    }
  }

  Widget _mobileTabAt({
    required int index,
    required HoroscopeResult result,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool isPaid,
  }) {
    if (!isPaid) {
      switch (index) {
        case 0:
          return _ChartsTab(
            result: result,
            birthDetails: widget.birthDetails,
            eventMoment: eventMoment,
            isEnglish: isEnglish,
            showRasiPlanetDegrees: false,
            showAlpDurationRanges: false,
            useDesktopRasiChart: false,
            scrollController: _chartsScrollController,
            onDashaTap: _openDashaTab,
            onAlpDashaTap: () => _openAlpDashaPage(result, eventMoment),
          );
        case 1:
          return DashaHierarchyTab(
            result: result,
            isPaid: widget.isPaid,
          );
        case 2:
          return HoroscopePanchangamTab(
            birthDetails: widget.birthDetails,
            isEnglish: isEnglish,
            referenceMoment: widget.birthDetails.dateTimeOfBirth,
          );
        default:
          return const SizedBox.shrink();
      }
    }

    switch (index) {
      case 0:
        return _ChartsTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
          showRasiPlanetDegrees: true,
          showAlpDurationRanges: true,
          useDesktopRasiChart: false,
          scrollController: _chartsScrollController,
          onDashaTap: _openDashaTab,
          onAlpDashaTap: () => _openAlpDashaPage(result, eventMoment),
        );
      case 1:
        return DashaHierarchyTab(
          result: result,
          isPaid: widget.isPaid,
        );
      case 2:
        return HoroscopePanchangamTab(
          birthDetails: widget.birthDetails,
          isEnglish: isEnglish,
          referenceMoment: widget.birthDetails.dateTimeOfBirth,
        );
      case 3:
        return HoroscopeAbTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 4:
        return HoroscopeArpTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 5:
        return HoroscopeGocharaTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 6:
        return HoroscopeRuleChartsTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 7:
        return HoroscopeNotesTab(
          birthDetails: widget.birthDetails,
          isEnglish: isEnglish,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _studioTabAt({
    required int index,
    required HoroscopeResult result,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool isPaid,
  }) {
    if (!isPaid) {
      switch (index) {
        case 0:
          return DashaHierarchyTab(
            result: result,
            isPaid: isPaid,
          );
        case 1:
          return HoroscopePanchangamTab(
            birthDetails: widget.birthDetails,
            isEnglish: isEnglish,
            referenceMoment: widget.birthDetails.dateTimeOfBirth,
          );
        default:
          return const SizedBox.shrink();
      }
    }

    switch (index) {
      case 0:
        return DashaHierarchyTab(
          result: result,
          isPaid: isPaid,
        );
      case 1:
        return HoroscopePanchangamTab(
          birthDetails: widget.birthDetails,
          isEnglish: isEnglish,
          referenceMoment: widget.birthDetails.dateTimeOfBirth,
        );
      case 2:
        return HoroscopeAbTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 3:
        return HoroscopeArpTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
          showPlanetDegrees: true,
        );
      case 4:
        return HoroscopeGocharaTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 5:
        return HoroscopeRuleChartsTab(
          result: result,
          birthDetails: widget.birthDetails,
          eventMoment: eventMoment,
        );
      case 6:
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

    final isWideStudio = AlpResponsive.isWideStudio(context);

    final List<Tab> tabs;
    if (isWideStudio) {
      tabs = <Tab>[
        Tab(text: isEnglish ? 'Dasha' : 'தசா'),
        Tab(text: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்'),
        if (isPaid) const Tab(text: 'AB'),
        if (isPaid) const Tab(text: 'ARP'),
        if (isPaid) Tab(text: isEnglish ? 'Transit' : 'கோட்சாரம்'),
        if (isPaid) Tab(text: isEnglish ? 'Rules' : 'விதிகள்'),
        if (isPaid) Tab(text: isEnglish ? 'Notes' : 'குறிப்பு'),
      ];
    } else {
      tabs = <Tab>[
        Tab(text: isEnglish ? 'Rasi' : 'ராசி'),
        Tab(text: isEnglish ? 'Dasha' : 'தசா'),
        Tab(text: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்'),
        if (isPaid) const Tab(text: 'AB'),
        if (isPaid) const Tab(text: 'ARP'),
        if (isPaid) Tab(text: isEnglish ? 'Transit' : 'கோட்சாரம்'),
        if (isPaid) Tab(text: isEnglish ? 'Rules' : 'விதிகள்'),
        if (isPaid) Tab(text: isEnglish ? 'Notes' : 'குறிப்பு'),
      ];
    }

    final index = _tabController.index.clamp(0, _tabCount - 1);

    final toolbarAndNav = ValueListenableBuilder<DateTime>(
      valueListenable: _navEventMoment,
      builder: (context, navMoment, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.isDemoChart)
              Container(
                margin: EdgeInsets.fromLTRB(
                  AlpResponsive.pageHorizontalPadding(context),
                  6,
                  AlpResponsive.pageHorizontalPadding(context),
                  4,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF2E1065)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD97706), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars_rounded, color: Color(0xFFFBBF24), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEnglish
                            ? '🌟 Demo Chart Active: All ALP Rules (1–5) unlocked for full evaluation!'
                            : '🌟 மாதிரி ஜாதகம்: ALP விதிகள் (1–5) முழு ஆய்வுக்காக திறக்கப்பட்டுள்ளது!',
                        style: const TextStyle(
                          color: Color(0xFFFEF3C7),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                onBirthDateChanged: widget.onBirthDateChanged,
                onBirthTimeCorrectionLocked: widget.onBirthTimeCorrectionLocked,
                onEventChanged: _onEventMomentChanged,
                onShare: shareCurrentTabReport,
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toolbarAndNav,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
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
                          child: AlpSmoothTabSwitcher(
                            currentIndex: index,
                            child: _studioTabAt(
                              index: index,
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
          child: AlpSmoothTabSwitcher(
            currentIndex: index,
            child: _mobileTabAt(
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
        useDesktopRasiChart ? 2 : AlpResponsive.pageHorizontalPadding(context),
        4,
        useDesktopRasiChart ? 2 : AlpResponsive.pageHorizontalPadding(context),
        AlpFormLayout.sectionGap,
      ),
      children: [
        HoroscopeChartsSummaryStrip(
          result: result,
          birthDetails: birthDetails,
          eventMoment: eventMoment,
          isEnglish: isEnglish,
          showDurationRanges: showAlpDurationRanges,
        ),
        const SizedBox(height: 6),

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
