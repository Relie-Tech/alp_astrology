import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'panchangam_hora_provider.dart';

final mukkunaVelaiCalculatorProvider = Provider<MukkunaVelaiCalculator>(
  (ref) => const MukkunaVelaiCalculator(),
);

final panchabhootaCalculatorProvider = Provider<PanchabhootaCalculator>(
  (ref) => const PanchabhootaCalculator(),
);

final panchangamMukkunaVelaiProvider =
    FutureProvider.family<MukkunaVelaiResult, PanchangamTimingsKey>(
        (ref, key) async {
  final riseSet = await ref.watch(panchangamRiseSetProvider(key).future);
  final calculator = ref.read(mukkunaVelaiCalculatorProvider);
  final day = DateTime(key.date.year, key.date.month, key.date.day);
  return calculator.calculate(date: day, riseSet: riseSet);
});

final panchangamPanchabhootaProvider =
    FutureProvider.family<PanchabhootaResult, PanchangamTimingsKey>(
        (ref, key) async {
  final riseSet = await ref.watch(panchangamRiseSetProvider(key).future);
  final calculator = ref.read(panchabhootaCalculatorProvider);
  final day = DateTime(key.date.year, key.date.month, key.date.day);
  return calculator.calculate(date: day, riseSet: riseSet);
});
