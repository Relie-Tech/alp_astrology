import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/gochara_analysis.dart';
import '../../engine/services/gochara_calculator_service.dart';
import 'engine_provider.dart';

/// Parameter object for [gocharaAnalysisProvider].
class GocharaQuery {
  const GocharaQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;

  @override
  bool operator ==(Object other) {
    return other is GocharaQuery &&
        other.birthDetails == birthDetails &&
        other.eventMoment.millisecondsSinceEpoch ==
            eventMoment.millisecondsSinceEpoch &&
        other.isEnglish == isEnglish;
  }

  @override
  int get hashCode => Object.hash(
        birthDetails,
        eventMoment.millisecondsSinceEpoch,
        isEnglish,
      );
}

/// Provides Gocharam (Transit) analytical results and Dual chart plotting.
final gocharaAnalysisProvider =
    FutureProvider.family<GocharaAnalysis, GocharaQuery>((ref, query) async {
  final natalResult =
      await ref.watch(horoscopeResultProvider(query.birthDetails).future);

  const calculator = GocharaCalculatorService();
  return calculator.calculate(
    natalResult: natalResult,
    birthDetails: query.birthDetails,
    eventMoment: query.eventMoment,
    isEnglish: query.isEnglish,
  );
});

