import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../horoscope/domain/entities/birth_details.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../../../../theme/alp_brand_colors.dart';
import '../../../../../theme/alp_typography.dart';
import '../../mappers/panchangam_transit_mapper.dart';
import '../../providers/panchangam_day_provider.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../horoscope_panchangam_list.dart';
import '../panchangam_skeleton.dart';

/// Panchangam tab on horoscope result — desktop ALP layout at birth / event day.
class HoroscopePanchangamTab extends ConsumerWidget {
  const HoroscopePanchangamTab({
    required this.birthDetails,
    required this.isEnglish,
    required this.referenceMoment,
    super.key,
  });

  final BirthDetails birthDetails;
  final bool isEnglish;
  final DateTime referenceMoment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<String>(
      valueListenable: sunriseMethodNotifier,
      builder: (context, sunriseMethod, _) {
        return ValueListenableBuilder<String>(
          valueListenable: horaFormulaNotifier,
          builder: (context, formula, __) {
            final selectedDate = DateTime(
              referenceMoment.year,
              referenceMoment.month,
              referenceMoment.day,
            );
            final place =
                PanchangamTransitMapper.placeFromBirthDetails(birthDetails);
            final timingsKey = panchangamTimingsKey(
              selectedDate: selectedDate,
              formula: formula,
              sunriseMethod: sunriseMethod,
              place: place,
              moment: referenceMoment,
            );
            final dayAsync = ref.watch(panchangamDayProvider(timingsKey));

            return dayAsync.when(
              loading: () => const PanchangamGridSkeleton(),
              error: (error, _) => _ErrorState(
                isEnglish: isEnglish,
                message: error.toString(),
              ),
              data: (result) => HoroscopePanchangamScroll(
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: AlpBrandColors.homeGold,
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish
                  ? 'Could not load Panchangam'
                  : 'பஞ்சாங்கம் ஏற்ற முடியவில்லை',
              textAlign: TextAlign.center,
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 12,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
