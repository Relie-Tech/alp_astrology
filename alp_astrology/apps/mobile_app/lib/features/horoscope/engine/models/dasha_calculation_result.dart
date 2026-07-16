import 'antardasha.dart';
import 'antardasha_timeline.dart';
import 'dasha_balance_at_birth.dart';
import 'dasha_balance_remaining.dart';
import 'dasha_timeline.dart';
import 'mahadasha.dart';
import 'pratyantardasha.dart';
import 'pranadasha.dart';
import 'sookshmadasha.dart';

/// Output of Vimshottari dasha calculation.
class DashaCalculationResult {
  /// Creates [DashaCalculationResult].
  const DashaCalculationResult({
    required this.currentMahadasha,
    required this.currentAntardasha,
    required this.currentPratyantardasha,
    required this.currentSookshmadasha,
    required this.currentPranadasha,
    required this.balanceAtBirth,
    required this.balanceRemaining,
    required this.timeline,
    required this.antardashaTimeline,
  });

  /// Mahadasha active at calculation time.
  final Mahadasha currentMahadasha;

  /// Antardasha active at calculation time.
  final Antardasha currentAntardasha;

  /// Pratyantardasha active at calculation time.
  final Pratyantardasha currentPratyantardasha;

  /// Sookshma dasha active at calculation time.
  final Sookshmadasha currentSookshmadasha;

  /// Prana dasha active at calculation time.
  final Pranadasha currentPranadasha;

  /// Remaining birth mahadasha balance.
  final DashaBalanceAtBirth balanceAtBirth;

  /// Remaining time in [currentMahadasha].
  final DashaBalanceRemaining balanceRemaining;

  /// Full mahadasha timeline from birth.
  final DashaTimeline timeline;

  /// Mahadasha timeline with full nested sub-periods.
  final AntardashaTimeline antardashaTimeline;

  /// Active mahadasha lord name.
  String get currentDashaLord => currentMahadasha.lord;

  /// Active antardasha lord name.
  String get currentAntardashaLord => currentAntardasha.lord;

  /// Active pratyantardasha lord name.
  String get currentPratyantardashaLord => currentPratyantardasha.lord;

  /// Active sookshma lord name.
  String get currentSookshmadashaLord => currentSookshmadasha.lord;

  /// Active prana lord name.
  String get currentPranadashaLord => currentPranadasha.lord;

  /// Text summary for UI display.
  List<String> get summaryLines {
    return <String>[
      'Current Mahadasha: ${currentMahadasha.lord}',
      'Current Antardasha: ${currentAntardasha.pathLabel}',
      'Current Pratyantardasha: ${currentPratyantardasha.pathLabel}',
      'Current Sookshma: ${currentSookshmadasha.pathLabel}',
      'Current Prana: ${currentPranadasha.pathLabel}',
      'Balance Remaining: ${balanceRemaining.label}',
    ];
  }
}
