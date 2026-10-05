import 'package:alp_domain/alp_domain.dart';
import 'package:sweph/sweph.dart';
import 'dart:io';

import '../mappers/planet_position_mapper.dart';
import '../models/alp_boundary_constants.dart';
import '../models/ephemeris_birth_input.dart';
import '../models/ephemeris_planet_position.dart';
import 'sweph_native_library_locator.dart';

/// Swiss Ephemeris integration for raw sidereal planetary longitudes.
class SwissEphemerisService {
  /// Creates a [SwissEphemerisService].
  SwissEphemerisService();

  static bool _initialized = false;
  static SiderealMode _activeSiderealMode = SiderealMode.SE_SIDM_LAHIRI;

  static const List<_PlanetSpec> _grahaPlanetsExceptNode = <_PlanetSpec>[
    _PlanetSpec('Sun', HeavenlyBody.SE_SUN),
    _PlanetSpec('Moon', HeavenlyBody.SE_MOON),
    _PlanetSpec('Mars', HeavenlyBody.SE_MARS),
    _PlanetSpec('Mercury', HeavenlyBody.SE_MERCURY),
    _PlanetSpec('Jupiter', HeavenlyBody.SE_JUPITER),
    _PlanetSpec('Venus', HeavenlyBody.SE_VENUS),
    _PlanetSpec('Saturn', HeavenlyBody.SE_SATURN),
  ];

  /// Ensures Swiss Ephemeris native bindings and sidereal ayanamsa are ready.
  ///
  /// [nativeLibraryPath] can point to a built `sweph` shared library when running
  /// tests outside a Flutter runner bundle.
  /// [siderealMode] defaults to Lahiri (`SE_SIDM_LAHIRI`).
  Future<void> initialize({
    String? nativeLibraryPath,
    SiderealMode siderealMode = SiderealMode.SE_SIDM_LAHIRI,
  }) async {
    if (!_initialized) {
      final isWeb = identical(0, 0.0);
      final resolvedLibraryPath = isWeb ? null : (nativeLibraryPath ?? SwephNativeLibraryLocator.locate());

      final epheFilesPath = _resolveEpheFilesPath();
      await Sweph.init(
        modulePath: resolvedLibraryPath,
        epheFilesPath: epheFilesPath,
      );
      _initialized = true;
    }

    applySiderealMode(siderealMode);
  }

  /// Always calls `swe_set_sid_mode`, bypassing any prior state checks.
  ///
  /// [Sweph.init] must have completed before calling this method.
  void applySiderealMode(SiderealMode siderealMode) {
    if (!_initialized) {
      throw StateError(
        'SwissEphemerisService.applySiderealMode requires initialize() first.',
      );
    }

    Sweph.swe_set_sid_mode(
      siderealMode,
      SiderealModeFlag.SE_SIDBIT_NONE,
      0.0,
      0.0,
    );
    _activeSiderealMode = siderealMode;
  }

  /// Sidereal mode last applied via [applySiderealMode].
  SiderealMode get activeSiderealMode => _activeSiderealMode;

  /// Calculates raw sidereal longitudes for the nine grahas.
  ///
  /// [useTrueNode] defaults to true (legacy ALP app parity).
  Future<List<EphemerisPlanetPosition>> calculatePlanetaryLongitudes(
    EphemerisBirthInput input, {
    SiderealMode? siderealMode,
    bool useTrueNode = true,
  }) async {
    await initialize(
      siderealMode: siderealMode ?? _activeSiderealMode,
    );

    final julianDay = _julianDayUt(input);
    final flags = SwephFlag.SEFLG_MOSEPH |
        SwephFlag.SEFLG_SIDEREAL |
        SwephFlag.SEFLG_SPEED;

    final rahuBody = useTrueNode
        ? HeavenlyBody.SE_TRUE_NODE
        : HeavenlyBody.SE_MEAN_NODE;
    final planets = <_PlanetSpec>[
      ..._grahaPlanetsExceptNode,
      _PlanetSpec('Rahu', rahuBody),
    ];

    final positions = <EphemerisPlanetPosition>[];
    for (final planet in planets) {
      final coordinates = Sweph.swe_calc_ut(julianDay, planet.body, flags);
      final longitude = _normalizeDegrees(coordinates.longitude);

      positions.add(
        EphemerisPlanetPosition(
          planetName: planet.name,
          longitude: longitude,
          latitude: coordinates.latitude,
          isRetrograde: coordinates.speedInLongitude < 0,
          speedDegreesPerDay: coordinates.speedInLongitude,
        ),
      );
    }

    final rahu = positions.lastWhere((position) => position.planetName == 'Rahu');
    positions.add(
      EphemerisPlanetPosition(
        planetName: 'Ketu',
        longitude: _normalizeDegrees(rahu.longitude + 180),
        latitude: -rahu.latitude,
        isRetrograde: rahu.isRetrograde,
        speedDegreesPerDay: rahu.speedDegreesPerDay,
      ),
    );

    return positions;
  }

  /// Calculates raw sidereal longitudes mapped to domain [PlanetPosition] values.
  Future<List<PlanetPosition>> calculateDomainPlanetPositions(
    EphemerisBirthInput input,
  ) async {
    final positions = await calculatePlanetaryLongitudes(input);
    return PlanetPositionMapper.toDomainList(positions);
  }

  /// Lahiri ayanamsa in degrees at the given birth input instant.
  Future<double> getAyanamsaDegrees(EphemerisBirthInput input) async {
    await initialize();
    final julianDay = _julianDayUt(input);
    return Sweph.swe_get_ayanamsa_ut(julianDay);
  }

  /// Sidereal ascendant (Lagna) in degrees for [input].
  ///
  /// [houseSystem] defaults to Sripati (`Hsys.S`) for legacy ALP app parity.
  Future<double> getSiderealAscendantLongitude(
    EphemerisBirthInput input, {
    Hsys houseSystem = Hsys.S,
  }) async {
    await initialize();

    final julianDay = _julianDayUt(input);
    final houseData = Sweph.swe_houses_ex(
      julianDay,
      SwephFlag.SEFLG_MOSEPH | SwephFlag.SEFLG_SIDEREAL,
      input.latitude,
      input.longitude,
      houseSystem,
    );

    return _normalizeDegrees(houseData.ascmc[0]);
  }

  /// Sidereal longitude (+ speed) for a single graha.
  ///
  /// [planetName] is one of Sun…Saturn, Rahu, or Ketu.
  Future<EphemerisPlanetPosition> calculatePlanetPosition(
    EphemerisBirthInput input, {
    required String planetName,
    SiderealMode? siderealMode,
    bool useTrueNode = true,
  }) async {
    await initialize(
      siderealMode: siderealMode ?? _activeSiderealMode,
    );

    final julianDay = _julianDayUt(input);
    final flags = SwephFlag.SEFLG_MOSEPH |
        SwephFlag.SEFLG_SIDEREAL |
        SwephFlag.SEFLG_SPEED;

    if (planetName == 'Ketu') {
      final rahu = await calculatePlanetPosition(
        input,
        planetName: 'Rahu',
        siderealMode: siderealMode,
        useTrueNode: useTrueNode,
      );
      return EphemerisPlanetPosition(
        planetName: 'Ketu',
        longitude: _normalizeDegrees(rahu.longitude + 180),
        latitude: -rahu.latitude,
        isRetrograde: rahu.isRetrograde,
        speedDegreesPerDay: rahu.speedDegreesPerDay,
      );
    }

    final body = _bodyForPlanet(
      planetName,
      useTrueNode: useTrueNode,
    );
    final coordinates = Sweph.swe_calc_ut(julianDay, body, flags);
    return EphemerisPlanetPosition(
      planetName: planetName,
      longitude: _normalizeDegrees(coordinates.longitude),
      latitude: coordinates.latitude,
      isRetrograde: coordinates.speedInLongitude < 0,
      speedDegreesPerDay: coordinates.speedInLongitude,
    );
  }

  HeavenlyBody _bodyForPlanet(
    String planetName, {
    required bool useTrueNode,
  }) {
    switch (planetName) {
      case 'Sun':
        return HeavenlyBody.SE_SUN;
      case 'Moon':
        return HeavenlyBody.SE_MOON;
      case 'Mars':
        return HeavenlyBody.SE_MARS;
      case 'Mercury':
        return HeavenlyBody.SE_MERCURY;
      case 'Jupiter':
        return HeavenlyBody.SE_JUPITER;
      case 'Venus':
        return HeavenlyBody.SE_VENUS;
      case 'Saturn':
        return HeavenlyBody.SE_SATURN;
      case 'Rahu':
        return useTrueNode
            ? HeavenlyBody.SE_TRUE_NODE
            : HeavenlyBody.SE_MEAN_NODE;
      default:
        throw ArgumentError.value(
          planetName,
          'planetName',
          'Unsupported planet for single-body ephemeris.',
        );
    }
  }

  /// Julian day (UT) for a local civil [moment].
  Future<double> julianDayUtFromLocalMoment({
    required DateTime localMoment,
    required double timezoneOffsetHours,
    String? nativeLibraryPath,
  }) async {
    await initialize(nativeLibraryPath: nativeLibraryPath);

    final input = inputForMoment(
      moment: localMoment,
      latitude: 0,
      longitude: 0,
      timezoneOffsetHours: timezoneOffsetHours,
    );
    return _julianDayUt(input);
  }

  /// Local civil time from Julian day (UT).
  Future<DateTime> localDateTimeFromJulianDayUt({
    required double julianDayUt,
    required double timezoneOffsetHours,
    String? nativeLibraryPath,
  }) async {
    await initialize(nativeLibraryPath: nativeLibraryPath);

    final utc = Sweph.swe_revjul(
      julianDayUt,
      CalendarType.SE_GREG_CAL,
    );
    final offsetMinutes = (timezoneOffsetHours * 60).round();
    final shifted = utc.add(Duration(minutes: offsetMinutes));
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
      shifted.millisecond,
      shifted.microsecond,
    );
  }

  /// Builds [EphemerisBirthInput] for an arbitrary local [moment].
  static EphemerisBirthInput inputForMoment({
    required DateTime moment,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
  }) {
    return EphemerisBirthInput(
      dateOfBirth: DateTime(moment.year, moment.month, moment.day),
      timeOfBirthHour: moment.hour,
      timeOfBirthMinute: moment.minute,
      timeOfBirthSecond: moment.second,
      latitude: latitude,
      longitude: longitude,
      timezone: 'UTC${timezoneOffsetHours >= 0 ? '+' : ''}$timezoneOffsetHours',
      timezoneOffsetHours: timezoneOffsetHours,
    );
  }

  double _julianDayUt(EphemerisBirthInput input) {
    final utc = _toUtcDateTime(input);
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

  DateTime _toUtcDateTime(EphemerisBirthInput input) {
    final local = DateTime(
      input.dateOfBirth.year,
      input.dateOfBirth.month,
      input.dateOfBirth.day,
      input.timeOfBirthHour,
      input.timeOfBirthMinute,
      input.timeOfBirthSecond,
    );

    final offsetMinutes = (input.resolvedTimezoneOffsetHours * 60).round();
    return local.subtract(Duration(minutes: offsetMinutes));
  }

  static double _normalizeDegrees(double degrees) {
    var normalized = degrees % 360;
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized;
  }

  String? _resolveEpheFilesPath() {
    final isWeb = identical(0, 0.0);
    if (isWeb) return null;
    
    try {
      if (!(Platform.isAndroid ||
          Platform.isIOS ||
          Platform.isLinux ||
          Platform.isMacOS ||
          Platform.isWindows)) {
        return null;
      }
    } catch (_) {
      return null;
    }

    final epheDir = Directory(
      '${Directory.systemTemp.path}${Platform.pathSeparator}sweph_ephe_files',
    );
    if (!epheDir.existsSync()) {
      epheDir.createSync(recursive: true);
    }
    return epheDir.path;
  }
}

class _PlanetSpec {
  const _PlanetSpec(this.name, this.body);

  final String name;
  final HeavenlyBody body;
}
