import '../models/alp_arp_constants.dart';
import '../models/alp_arp_result.dart';
import '../models/alp_calibration.dart';
import '../utils/angle_utils.dart';
import 'alp_progression_service.dart';

/// Computes ARP — Moon anchor + Vimshottari-scaled calendar-age progression.
///
/// ARP answers which rasi/nakshatra pada the active Vimshottari dhisai wheel
/// occupies on the chart. Uses the same inventor age→arc buckets as ALP,
/// scaled by [AlpArpConstants.progressionScale] (120 ÷ 313).
class AlpArpEngine {
  /// Creates [AlpArpEngine].
  const AlpArpEngine({
    this.calibration = AlpProgressionCalibration.legacy,
  });

  /// Vikalai calibration shared with ALP progression.
  final AlpProgressionCalibration calibration;

  /// Resolves ARP at [eventLocalDateTime].
  AlpArpResult calculate({
    required double birthMoonLongitude,
    required DateTime birthDateTime,
    required DateTime eventLocalDateTime,
  }) {
    final alpProgression = AlpProgressionService.progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: eventLocalDateTime,
      calibration: calibration,
    );
    final progression =
        alpProgression * AlpArpConstants.progressionScale;
    final arpLongitude = AngleUtils.normalizeLongitude(
      birthMoonLongitude + progression,
    );

    return AlpArpResult(
      birthMoonLongitude: birthMoonLongitude,
      progressionLongitude: progression,
      arpLongitude: arpLongitude,
    );
  }
}
