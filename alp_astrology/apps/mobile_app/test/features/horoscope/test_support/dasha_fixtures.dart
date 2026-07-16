import 'package:alp_mobile_app/features/horoscope/engine/models/antardasha_timeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_balance_at_birth.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_balance_remaining.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_calculation_result.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_timeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/mahadasha.dart';
import 'package:alp_mobile_app/features/horoscope/engine/services/vimshottari_antardasha_engine.dart';

/// Builds a [DashaCalculationResult] for presentation/engine tests.
DashaCalculationResult buildTestDashaCalculationResult({
  Mahadasha? currentMahadasha,
  DateTime? referenceDate,
}) {
  final mahadasha = currentMahadasha ??
      Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19),
        endAt: DateTime(2029, 12, 19),
        durationYears: 16,
      );
  final timeline = DashaTimeline(mahadashas: [mahadasha]);
  const antardashaEngine = VimshottariAntardashaEngine();
  final activeDate = referenceDate ?? DateTime(2025, 6, 16);
  final antardashaTimeline = antardashaEngine.generate(
    timeline: timeline,
    referenceDate: activeDate,
  );
  final currentAntardasha = antardashaEngine.currentAntardasha(
    timeline: antardashaTimeline,
    referenceDate: activeDate,
  );
  final currentPratyantardasha = antardashaEngine.currentPratyantardasha(
    timeline: antardashaTimeline,
    referenceDate: activeDate,
  );
  final currentSookshmadasha = antardashaEngine.currentSookshmadasha(
    timeline: antardashaTimeline,
    referenceDate: activeDate,
  );
  final currentPranadasha = antardashaEngine.currentPranadasha(
    timeline: antardashaTimeline,
    referenceDate: activeDate,
  );

  return DashaCalculationResult(
    currentMahadasha: mahadasha,
    currentAntardasha: currentAntardasha,
    currentPratyantardasha: currentPratyantardasha,
    currentSookshmadasha: currentSookshmadasha,
    currentPranadasha: currentPranadasha,
    balanceAtBirth: const DashaBalanceAtBirth(
      lord: 'Sun',
      years: 4,
      yearsPart: 4,
      monthsPart: 0,
      daysPart: 0,
    ),
    balanceRemaining: const DashaBalanceRemaining(
      lord: 'Jupiter',
      years: 3,
      yearsPart: 3,
      monthsPart: 0,
      daysPart: 0,
    ),
    timeline: timeline,
    antardashaTimeline: antardashaTimeline,
  );
}
