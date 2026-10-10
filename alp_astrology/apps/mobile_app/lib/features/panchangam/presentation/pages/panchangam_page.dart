import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../mappers/panchangam_display_mapper.dart';
import '../models/panchangam_place.dart';
import '../models/panchangam_tab.dart';
import '../providers/panchangam_day_provider.dart';
import '../providers/panchangam_hora_provider.dart';
import '../services/panchangam_share_service.dart';
import '../widgets/alp_premium_tab_bar.dart';
import '../widgets/panchangam_date_navigator.dart';
import '../widgets/panchangam_view_mode_toggle.dart';
import '../widgets/tabs/panchangam_month_tab.dart';
import '../widgets/tabs/panchangam_grid_tab.dart';
import '../widgets/tabs/panchangam_hora_tab.dart';
import '../widgets/tabs/panchangam_kundali_tab.dart';
import '../widgets/tabs/panchangam_mukkuna_velai_tab.dart';
import '../widgets/tabs/panchangam_pancha_pakshi_tab.dart';
import '../widgets/tabs/panchangam_panchabhoota_tab.dart';

/// Panchangam grid hub with day navigation and section tabs.
class PanchangamPage extends ConsumerStatefulWidget {
  const PanchangamPage({super.key});

  @override
  ConsumerState<PanchangamPage> createState() => _PanchangamPageState();
}

class _PanchangamPageState extends ConsumerState<PanchangamPage>
    with SingleTickerProviderStateMixin {
  late DateTime _selectedDate;
  late DateTime _focusedMonth;
  late bool _isMonthView;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _focusedMonth = DateTime(now.year, now.month);
    _isMonthView = false;
    _tabController = TabController(
      length: PanchangamTab.values.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _shiftDay(int delta) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: delta));
    });
  }

  Future<void> _pickDate(bool isEnglish) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: isEnglish ? 'Select date' : 'தேதி தேர்வு',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AlpBrandColors.homeGold,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _openDayView(DateTime date) {
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _focusedMonth = DateTime(date.year, date.month);
      _isMonthView = false;
    });
  }

  Future<void> _sharePanchangam(bool isEnglish) async {
    final timingsKey = panchangamTimingsKey(
      selectedDate: _selectedDate,
      formula: horaFormulaNotifier.value,
      sunriseMethod: sunriseMethodNotifier.value,
    );

    try {
      final result =
          await ref.read(panchangamDayProvider(timingsKey).future);
      if (!mounted) {
        return;
      }
      await PanchangamShareService.shareDayReport(
        context: context,
        result: result,
        selectedDate: _selectedDate,
        placeLabel: PanchangamPlace.defaultPlace.label ?? 'Chennai',
        isEnglish: isEnglish,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Unable to share Panchangam.'
                : 'பஞ்சாங்கத்தை பகிர முடியவில்லை.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return Scaffold(
          backgroundColor: AlpBrandColors.homeCream,
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'Panchangam' : 'பஞ்சாங்கம்',
            showShare: true,
            onShare: () => _sharePanchangam(isEnglish),
          ),
          body: AlpResponsiveScreen(
            top: false,
            child: Stack(
              children: [
                const AlpScreenWatermark(),
                if (AlpResponsive.isWideStudio(context))
                  _buildDesktopLayout(context, isEnglish)
                else
                  _buildMobileLayout(context, isEnglish),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isEnglish) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: AlpResponsive.contentMaxWidth(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PanchangamViewModeToggle(
              isMonthView: _isMonthView,
              isEnglish: isEnglish,
              onChanged: (isMonth) {
                setState(() {
                  _isMonthView = isMonth;
                  if (isMonth) {
                    _focusedMonth = DateTime(
                      _selectedDate.year,
                      _selectedDate.month,
                    );
                  }
                });
              },
            ),
            if (_isMonthView)
              Expanded(
                child: PanchangamMonthView(
                  focusedMonth: _focusedMonth,
                  isEnglish: isEnglish,
                  onMonthChanged: (month) {
                    setState(() {
                      _focusedMonth = DateTime(month.year, month.month);
                    });
                  },
                  onDateSelected: _openDayView,
                ),
              )
            else ...[
              _PanchangamScreenHeader(
                selectedDate: _selectedDate,
                isEnglish: isEnglish,
                onPreviousDay: () => _shiftDay(-1),
                onNextDay: () => _shiftDay(1),
                onPickDate: () => _pickDate(isEnglish),
              ),
              AlpPremiumTabBar(
                controller: _tabController,
                tabs: [
                  for (final tab in PanchangamTab.values)
                    Tab(text: tab.label(isEnglish: isEnglish)),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: _buildTabViews(isEnglish),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, bool isEnglish) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AlpResponsive.pageHorizontalPadding(context),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Pane: Always show the Month Calendar
          Expanded(
            flex: 11,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.5),
                      ),
                      boxShadow: AlpBrandColors.homeCardShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: PanchangamMonthView(
                      focusedMonth: _focusedMonth,
                      isEnglish: isEnglish,
                      onMonthChanged: (month) {
                        setState(() {
                          _focusedMonth = DateTime(month.year, month.month);
                        });
                      },
                      onDateSelected: _openDayView,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          const SizedBox(width: 24),
          // Right Pane: Always show the selected day's details (Grid/Tabs)
          Expanded(
            flex: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                _PanchangamScreenHeader(
                  selectedDate: _selectedDate,
                  isEnglish: isEnglish,
                  onPreviousDay: () => _shiftDay(-1),
                  onNextDay: () => _shiftDay(1),
                  onPickDate: () => _pickDate(isEnglish),
                ),
                AlpPremiumTabBar(
                  controller: _tabController,
                  tabs: [
                    for (final tab in PanchangamTab.values)
                      Tab(text: tab.label(isEnglish: isEnglish)),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: _buildTabViews(isEnglish),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTabViews(bool isEnglish) {
    return [
      PanchangamGridTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
      PanchangamKundaliTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
      PanchangamHoraTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
      PanchangamPanchaPakshiTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
      PanchangamPanchabhootaTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
      PanchangamMukkunaVelaiTab(
        selectedDate: _selectedDate,
        isEnglish: isEnglish,
      ),
    ];
  }
}

class _PanchangamScreenHeader extends ConsumerWidget {
  const _PanchangamScreenHeader({
    required this.selectedDate,
    required this.isEnglish,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final bool isEnglish;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<String>(
      valueListenable: sunriseMethodNotifier,
      builder: (context, sunriseMethod, _) {
        return ValueListenableBuilder<String>(
          valueListenable: horaFormulaNotifier,
          builder: (context, formula, __) {
            final timingsKey = panchangamTimingsKey(
              selectedDate: selectedDate,
              formula: formula,
              sunriseMethod: sunriseMethod,
            );
            final dayAsync = ref.watch(panchangamDayProvider(timingsKey));

            final tamilLine = dayAsync.maybeWhen(
              data: (result) {
                final weekday = PanchangamDisplayMapper.weekday(
                  result.weekday.primary,
                  isEnglish: isEnglish,
                );
                final monthDay = PanchangamDisplayMapper.tamilMonthWithDay(
                  englishMonth: result.tamilMonth.primary,
                  dayText: result.tamilMonth.secondary,
                  isEnglish: isEnglish,
                );
                return '$monthDay · $weekday';
              },
              orElse: () => null,
            );

            return PanchangamDateNavigator(
              selectedDate: selectedDate,
              isEnglish: isEnglish,
              tamilDateLine: tamilLine,
              tamilDateLoading: dayAsync.isLoading,
              onPreviousDay: onPreviousDay,
              onNextDay: onNextDay,
              onPickDate: onPickDate,
            );
          },
        );
      },
    );
  }
}
