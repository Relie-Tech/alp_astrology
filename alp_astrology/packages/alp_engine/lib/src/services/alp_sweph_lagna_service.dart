import 'package:sweph/sweph.dart';

import '../models/ephemeris_birth_input.dart';
import 'swiss_ephemeris_service.dart';

/// Swiss-Ephemeris-backed ALP lagna evaluation and directed ascendant lookup.
class AlpSwephLagnaService {
  /// Creates [AlpSwephLagnaService].
  AlpSwephLagnaService({
    SwissEphemerisService? ephemerisService,
  }) : _ephemerisService = ephemerisService ?? SwissEphemerisService();

  final SwissEphemerisService _ephemerisService;

  /// Resolves sidereal birth lagna from Swiss Ephemeris houses at birth.
  Future<double> resolveBirthLagna({
    required DateTime birthDateTime,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    String? nativeLibraryPath,
  }) async {
    await _ephemerisService.initialize(nativeLibraryPath: nativeLibraryPath);

    final birthInput = SwissEphemerisService.inputForMoment(
      moment: birthDateTime,
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: timezoneOffsetHours,
    );

    return _ephemerisService.getSiderealAscendantLongitude(birthInput);
  }

  /// Sidereal ascendant at [moment] for birth coordinates (event-time sample).
  Future<double> siderealAscendantAt({
    required DateTime moment,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    String? nativeLibraryPath,
  }) async {
    await _ephemerisService.initialize(nativeLibraryPath: nativeLibraryPath);

    final input = SwissEphemerisService.inputForMoment(
      moment: moment,
      latitude: latitude,
      longitude: longitude,
      timezoneOffsetHours: timezoneOffsetHours,
    );

    return _ephemerisService.getSiderealAscendantLongitude(input);
  }

  /// Julian day (UT) for a local [moment] using Swiss Ephemeris UTC conversion.
  Future<double> julianDayUtForMoment({
    required DateTime moment,
    required double timezoneOffsetHours,
    String? nativeLibraryPath,
  }) async {
    await _ephemerisService.initialize(nativeLibraryPath: nativeLibraryPath);

    final utc = moment.subtract(
      Duration(minutes: (timezoneOffsetHours * 60).round()),
    );
    final julianDays = Sweph.swe_utc_to_jd(
      utc.year,
      utc.month,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second + utc.millisecond / 1000.0,
      CalendarType.SE_GREG_CAL,
    );
    return julianDays[1];
  }
}
