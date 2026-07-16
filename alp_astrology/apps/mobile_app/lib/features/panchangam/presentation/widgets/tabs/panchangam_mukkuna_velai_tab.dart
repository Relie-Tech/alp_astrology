import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../mappers/panchangam_timed_slots_mapper.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../../providers/panchangam_timed_slots_provider.dart';
import '../panchangam_timed_slots_table.dart';

/// Mukkuna Velai (three-guna) timetable for the selected day.
class PanchangamMukkunaVelaiTab extends ConsumerWidget {
  const PanchangamMukkunaVelaiTab({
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
            final async = ref.watch(panchangamMukkunaVelaiProvider(key));

            return async.when(
              loading: () => PanchangamTimedSlotsLoading(
                message: isEnglish
                    ? 'Calculating Mukkuna Velai…'
                    : 'முக்குண வேளை கணக்கிடப்படுகிறது…',
              ),
              error: (error, _) => PanchangamTimedSlotsError(
                title: isEnglish
                    ? 'Could not load Mukkuna Velai'
                    : 'முக்குண வேளை ஏற்ற முடியவில்லை',
                message: error.toString(),
              ),
              data: (result) => ListView(
                padding: const EdgeInsets.fromLTRB(
                  AlpFormLayout.pageH,
                  8,
                  AlpFormLayout.pageH,
                  AlpFormLayout.sectionGap,
                ),
                children: [
                  PanchangamTimedSlotsTable(
                    slots: result.slots,
                    valueHeader:
                        isEnglish ? 'Mukkuna Velai' : 'முக்குண வேளை',
                    isEnglish: isEnglish,
                    labelForKey: (key) => PanchangamTimedSlotsMapper.mukkunaGuna(
                      key,
                      isEnglish: isEnglish,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
