import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../../providers/panchangam_pancha_pakshi_provider.dart';

/// Pancha Pakshi grid matching the ALP reference table layout.
class PanchangamPanchaPakshiTab extends ConsumerWidget {
  const PanchangamPanchaPakshiTab({
    required this.selectedDate,
    required this.isEnglish,
    super.key,
  });

  final DateTime selectedDate;
  final bool isEnglish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<String>(
      valueListenable: sunriseMethodNotifier,
      builder: (context, sunriseMethod, _) {
        return ValueListenableBuilder<String>(
          valueListenable: horaFormulaNotifier,
          builder: (context, formula, __) {
            final key = panchangamTimingsKey(
              selectedDate: selectedDate,
              formula: formula,
              sunriseMethod: sunriseMethod,
            );
            final pakshiAsync = ref.watch(panchangamPanchaPakshiProvider(key));

            return pakshiAsync.when(
              loading: () => _LoadingState(isEnglish: isEnglish),
              error: (error, _) => _ErrorState(
                isEnglish: isEnglish,
                message: error.toString(),
              ),
              data: (result) => _PanchaPakshiTable(
                result: result,
                isEnglish: isEnglish,
              ),
            );
          },
        );
      },
    );
  }
}

class _PanchaPakshiTable extends StatelessWidget {
  const _PanchaPakshiTable({
    required this.result,
    required this.isEnglish,
  });

  final PanchaPakshiResult result;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm:ss');
    final pakshaLabel = result.isShuklaPaksha
        ? (isEnglish ? 'Shukla Paksha' : 'வளர்பிறை')
        : (isEnglish ? 'Krishna Paksha' : 'தேய்பிறை');

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        8,
        AlpFormLayout.pageH,
        AlpFormLayout.sectionGap,
      ),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder,
            ),
          ),
          child: Text(
            pakshaLabel,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
            ),
            boxShadow: AlpBrandColors.homeCardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FixedColumns(
                rows: result.rows,
                timeFormat: timeFormat,
                isEnglish: isEnglish,
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _BirdColumns(
                    rows: result.rows,
                    isEnglish: isEnglish,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FixedColumns extends StatelessWidget {
  const _FixedColumns({
    required this.rows,
    required this.timeFormat,
    required this.isEnglish,
  });

  final List<PanchaPakshiYamaRow> rows;
  final DateFormat timeFormat;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final headerStyle = GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );
    final cellStyle = GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AlpBrandColors.textPrimary,
    );

    return SizedBox(
      width: 148,
      child: Column(
        children: [
          Container(
            height: 44,
            color: AlpBrandColors.homeGold,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 42,
                  child: Text(
                    isEnglish ? 'S.No' : 'எண்',
                    style: headerStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    isEnglish ? 'End Time' : 'முடிவு நேரம்',
                    style: headerStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          for (final row in rows)
            Container(
              height: 42,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 42,
                    child: Text(
                      '${row.serial}',
                      style: cellStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      timeFormat.format(row.endTime),
                      style: cellStyle.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BirdColumns extends StatelessWidget {
  const _BirdColumns({
    required this.rows,
    required this.isEnglish,
  });

  final List<PanchaPakshiYamaRow> rows;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    const columnWidth = 92.0;
    final headerStyle = GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );

    return SizedBox(
      width: columnWidth * PanchaPakshiBird.values.length,
      child: Column(
        children: [
          Container(
            height: 44,
            color: AlpBrandColors.homeGold,
            child: Row(
              children: [
                for (final bird in PanchaPakshiBird.values)
                  SizedBox(
                    width: columnWidth,
                    child: Text(
                      _birdLabel(bird, isEnglish),
                      style: headerStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          for (final row in rows)
            Container(
              height: 42,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: Row(
                children: [
                  for (var index = 0; index < row.activities.length; index++)
                    _ActivityCell(
                      width: columnWidth,
                      activity: row.activities[index],
                      isEnglish: isEnglish,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _birdLabel(PanchaPakshiBird bird, bool isEnglish) {
    if (isEnglish) {
      switch (bird) {
        case PanchaPakshiBird.vulture:
          return 'Vulture';
        case PanchaPakshiBird.owl:
          return 'Owl';
        case PanchaPakshiBird.crow:
          return 'Crow';
        case PanchaPakshiBird.cock:
          return 'Cock';
        case PanchaPakshiBird.peacock:
          return 'Peacock';
      }
    }

    switch (bird) {
      case PanchaPakshiBird.vulture:
        return 'வல்லூறு';
      case PanchaPakshiBird.owl:
        return 'ஆந்தை';
      case PanchaPakshiBird.crow:
        return 'காகம்';
      case PanchaPakshiBird.cock:
        return 'கோழி';
      case PanchaPakshiBird.peacock:
        return 'மயில்';
    }
  }
}

class _ActivityCell extends StatelessWidget {
  const _ActivityCell({
    required this.width,
    required this.activity,
    required this.isEnglish,
  });

  final double width;
  final PanchaPakshiActivity activity;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final label = _activityLabel(activity, isEnglish);
    final color = _activityColor(activity);

    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: Colors.black.withValues(alpha: 0.06)),
        ),
        color: color.withValues(alpha: 0.08),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  static String _activityLabel(
    PanchaPakshiActivity activity,
    bool isEnglish,
  ) {
    if (isEnglish) {
      switch (activity) {
        case PanchaPakshiActivity.rule:
          return 'Rule';
        case PanchaPakshiActivity.eat:
          return 'Eat';
        case PanchaPakshiActivity.walk:
          return 'Walk';
        case PanchaPakshiActivity.sleep:
          return 'Sleep';
        case PanchaPakshiActivity.die:
          return 'Die';
      }
    }

    switch (activity) {
      case PanchaPakshiActivity.rule:
        return 'அரசு';
      case PanchaPakshiActivity.eat:
        return 'உண்';
      case PanchaPakshiActivity.walk:
        return 'நடை';
      case PanchaPakshiActivity.sleep:
        return 'துயில்';
      case PanchaPakshiActivity.die:
        return 'சாவு';
    }
  }

  static Color _activityColor(PanchaPakshiActivity activity) {
    switch (activity) {
      case PanchaPakshiActivity.rule:
        return const Color(0xFF2E7D32);
      case PanchaPakshiActivity.eat:
        return const Color(0xFF1565C0);
      case PanchaPakshiActivity.walk:
        return const Color(0xFF6D4C41);
      case PanchaPakshiActivity.sleep:
        return const Color(0xFF757575);
      case PanchaPakshiActivity.die:
        return const Color(0xFFC62828);
    }
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AlpBrandColors.homeGold),
          const SizedBox(height: 16),
          Text(
            isEnglish
                ? 'Calculating Pancha Pakshi…'
                : 'பஞ்ச பட்சி கணக்கிடப்படுகிறது…',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AlpBrandColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.isEnglish,
    required this.message,
  });

  final bool isEnglish;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          isEnglish
              ? 'Unable to calculate Pancha Pakshi: $message'
              : 'பஞ்ச பட்சி கணக்கிட முடியவில்லை: $message',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AlpBrandColors.textSecondary),
        ),
      ),
    );
  }
}
