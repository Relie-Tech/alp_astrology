import '../models/age_result.dart';
import '../models/alp_calibration.dart';
import '../utils/angle_utils.dart';
import 'age_calculation_service.dart';

/// ALP calendar-age → sidereal arc progression (3° per year, 1.25 vikalai/h).
abstract final class AlpProgressionService {
  static const AgeCalculationService _ageService = AgeCalculationService();

  static const AlpProgressionCalibration _defaultCalibration =
      AlpProgressionCalibration.legacy;

  /// Sidereal ALP longitude at [moment] from birth anchor.
  static double alpLongitudeAt({
    required double birthLagnaLongitude,
    required DateTime birthDateTime,
    required DateTime moment,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    final progression = progressionDegreesBetween(
      birthDateTime: birthDateTime,
      moment: moment,
      calibration: calibration,
    );
    return AngleUtils.normalizeLongitude(
      birthLagnaLongitude + progression,
    );
  }

  /// Signed progression degrees from [birthDateTime] to [moment].
  static double progressionDegreesBetween({
    required DateTime birthDateTime,
    required DateTime moment,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    if (moment.isAtSameMomentAs(birthDateTime)) {
      return 0;
    }

    if (moment.isAfter(birthDateTime)) {
      final age = _ageService.calculate(
        birthDateTime: birthDateTime,
        currentDateTime: moment,
      );
      return progressionDegreesFromAge(age, calibration: calibration);
    }

    final age = _ageService.calculate(
      birthDateTime: moment,
      currentDateTime: birthDateTime,
    );
    return -progressionDegreesFromAge(age, calibration: calibration);
  }

  /// Converts calendar age to progression degrees via inventor vikalai buckets.
  static double progressionDegreesFromAge(
    AgeResult age, {
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    final totalVikalai = _totalVikalaiFromAge(age, calibration) +
        calibration.vikalaiCycleCorrectionForAge(
          years: age.years,
          months: age.months,
          days: age.days,
        );
    return totalVikalai / calibration.vikalaiPerDegree;
  }

  static double _totalVikalaiFromAge(
    AgeResult age,
    AlpProgressionCalibration calibration,
  ) {
    final clockSeconds =
        age.hours * 3600 + age.minutes * 60 + age.seconds;
    return age.years * calibration.vikalaiPerYear +
        age.months * calibration.vikalaiPerMonth +
        age.days * calibration.vikalaiPerDay +
        (clockSeconds / calibration.secondsPerVikalai);
  }

  /// Converts progression degrees into inventor calendar-age components.
  static AgeResult ageFromProgressionDegrees(
    double degrees, {
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    if (degrees < 0) {
      final positive = ageFromProgressionDegrees(
        -degrees,
        calibration: calibration,
      );
      return AgeResult(
        years: -positive.years,
        months: -positive.months,
        days: -positive.days,
        hours: -positive.hours,
        minutes: -positive.minutes,
        seconds: -positive.seconds,
      );
    }

    var scaledDegrees = degrees;
    if (degrees > 0) {
      for (var i = 0; i < 3; i++) {
        final ageGuess = _ageFromScaledDegrees(scaledDegrees, calibration);
        final correctionVikalai = calibration.vikalaiCycleCorrectionForAge(
          years: ageGuess.years,
          months: ageGuess.months,
          days: ageGuess.days,
        );
        scaledDegrees =
            (degrees * calibration.vikalaiPerDegree - correctionVikalai) /
                calibration.vikalaiPerDegree;
      }
    }

    return _ageFromScaledDegrees(scaledDegrees, calibration);
  }

  static AgeResult _ageFromScaledDegrees(
    double degrees,
    AlpProgressionCalibration calibration,
  ) {
    var remainingVikalai = degrees * calibration.vikalaiPerDegree;

    final years = (remainingVikalai / calibration.vikalaiPerYear).floor();
    remainingVikalai -= years * calibration.vikalaiPerYear;

    final months = (remainingVikalai / calibration.vikalaiPerMonth).floor();
    remainingVikalai -= months * calibration.vikalaiPerMonth;

    final days = (remainingVikalai / calibration.vikalaiPerDay).floor();
    remainingVikalai -= days * calibration.vikalaiPerDay;

    final totalSeconds =
        (remainingVikalai * calibration.secondsPerVikalai).round();
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    return AgeResult(
      years: years,
      months: months,
      days: days,
      hours: hours,
      minutes: minutes,
      seconds: seconds,
    );
  }

  /// Applies progression [degrees] forward from [anchor] using calendar age.
  static DateTime dateTimeAfterArc({
    required DateTime anchor,
    required double degrees,
    required AgeCalculationService ageService,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    final age = ageFromProgressionDegrees(degrees, calibration: calibration);
    return ageService.addAgeComponents(
      birthDateTime: anchor,
      age: age,
    );
  }

  /// Rewinds progression [degrees] backward from [anchor] using calendar age.
  static DateTime dateTimeBeforeArc({
    required DateTime anchor,
    required double degrees,
    required AgeCalculationService ageService,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    final age = ageFromProgressionDegrees(degrees, calibration: calibration);
    return ageService.subtractAgeComponents(
      dateTime: anchor,
      age: age,
    );
  }

  /// Finds the calendar instant when cumulative progression equals [targetDegrees].
  static DateTime dateTimeForProgressionDegrees({
    required DateTime birthDateTime,
    required double targetDegrees,
    required DateTime searchFrom,
    required DateTime searchTo,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    if (searchTo.isBefore(searchFrom)) {
      throw ArgumentError('searchTo must not be before searchFrom.');
    }

    var low = searchFrom;
    var high = searchTo;

    while (high.difference(low).inSeconds > 1) {
      final midMillis =
          (low.millisecondsSinceEpoch + high.millisecondsSinceEpoch) ~/ 2;
      final mid = DateTime.fromMillisecondsSinceEpoch(midMillis);
      final midProgression = progressionDegreesBetween(
        birthDateTime: birthDateTime,
        moment: mid,
        calibration: calibration,
      );

      if (midProgression < targetDegrees) {
        low = mid;
      } else {
        high = mid;
      }
    }

    return high;
  }

  /// Calendar instant when cumulative ALP progression from [birthDateTime]
  /// equals [progressionDegrees] (inventor vikalai / 3°-per-year rule).
  static DateTime momentAtProgressionDegrees({
    required DateTime birthDateTime,
    required double progressionDegrees,
    AlpProgressionCalibration calibration = _defaultCalibration,
  }) {
    if (progressionDegrees == 0) {
      return birthDateTime;
    }

    const ageService = AgeCalculationService();
    final age = ageFromProgressionDegrees(
      progressionDegrees.abs(),
      calibration: calibration,
    );

    return progressionDegrees > 0
        ? ageService.addAgeComponents(
            birthDateTime: birthDateTime,
            age: age,
          )
        : ageService.subtractAgeComponents(
            dateTime: birthDateTime,
            age: age,
          );
  }

  // Legacy aliases for tests and callers referencing old constants.
  static double get degreesPerYear => 3;
  static double get degreesPerMonth => 0.25;
  static double get degreesPerDay => 30 / 3600;
  static int get secondsPerVikalai =>
      AlpProgressionCalibration.legacy.secondsPerVikalai.round();
}
