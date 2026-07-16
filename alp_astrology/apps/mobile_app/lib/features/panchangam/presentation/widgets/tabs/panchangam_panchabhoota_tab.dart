import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../../mappers/panchangam_timed_slots_mapper.dart';
import '../../providers/panchangam_hora_provider.dart';
import '../../providers/panchangam_timed_slots_provider.dart';
import '../panchangam_timed_slots_table.dart';

/// Panchabhoota Thatuvam timetable for the selected day.
class PanchangamPanchabhootaTab extends ConsumerWidget {
  const PanchangamPanchabhootaTab({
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
            final async = ref.watch(panchangamPanchabhootaProvider(key));

            return async.when(
              loading: () => PanchangamTimedSlotsLoading(
                message: isEnglish
                    ? 'Calculating Panchabhoota…'
                    : 'பஞ்சபூத தத்துவம் கணக்கிடப்படுகிறது…',
              ),
              error: (error, _) => PanchangamTimedSlotsError(
                title: isEnglish
                    ? 'Could not load Panchabhoota'
                    : 'பஞ்சபூத தத்துவம் ஏற்ற முடியவில்லை',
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
                    valueHeader: isEnglish
                        ? 'Panchabhoota'
                        : 'பஞ்சபூத தத்துவம்',
                    isEnglish: isEnglish,
                    labelForKey: (key) => PanchangamTimedSlotsMapper
                        .panchabhootaElement(key, isEnglish: isEnglish),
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
