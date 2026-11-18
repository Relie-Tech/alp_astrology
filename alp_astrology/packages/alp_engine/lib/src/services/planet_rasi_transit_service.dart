import 'package:sweph/sweph.dart';
import '../models/ephemeris_birth_input.dart';
import 'swiss_ephemeris_service.dart';

/// One vakram (retrograde) window.
class PlanetVakramPeriod {
  const PlanetVakramPeriod({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;
}

/// Stationary (sthambana) window around a direction change.
class PlanetSthambanaPeriod {
  const PlanetSthambanaPeriod({
    required this.directToRetro,
    required this.start,
    required this.end,
  });

  /// True = Direct→Retro; false = Retro→Direct.
  final bool directToRetro;
  final DateTime start;
  final DateTime end;
}

/// Current rasi occupation window for one graha.
class PlanetRasiTransit {
  const PlanetRasiTransit({
    required this.planetName,
    required this.signName,
    required this.signIndex,
    required this.longitude,
    required this.isRetrograde,
    required this.start,
    required this.end,
    this.leaveToPreviousAsRetro,
    this.reEntry,
    this.vakramPeriods = const <PlanetVakramPeriod>[],
    this.sthambanaPeriods = const <PlanetSthambanaPeriod>[],
  });

  final String planetName;
  final String signName;
  final int signIndex;
  final double longitude;
  final bool isRetrograde;
  final DateTime start;
  final DateTime end;

  /// Left this sign into the previous sign while retrograde.
  final DateTime? leaveToPreviousAsRetro;

  /// Re-entered this sign after [leaveToPreviousAsRetro].
  final DateTime? reEntry;

  /// Vakram windows fully inside the displayed sign occupation.
  final List<PlanetVakramPeriod> vakramPeriods;

  /// Sthambana windows (speed below 0.2'/day) around stations.
  final List<PlanetSthambanaPeriod> sthambanaPeriods;

  /// Sun / Moon / Rahu — no vakram or sthambana in ALP transit UI.
  bool get supportsVakram => PlanetRasiTransitService.supportsVakram(planetName);

  DateTime? get retroStart =>
      vakramPeriods.isEmpty ? null : vakramPeriods.first.start;

  DateTime? get retroEnd =>
      vakramPeriods.isEmpty ? null : vakramPeriods.first.end;
}

/// Finds current rasi start/end for Sun → Rahu via Swiss Ephemeris.
class PlanetRasiTransitService {
  PlanetRasiTransitService(
    this._ephemeris, {
    this.siderealMode,
    this.useTrueNode = true,
  });

  final SwissEphemerisService _ephemeris;
  final SiderealMode? siderealMode;
  final bool useTrueNode;

  /// 0.2 arc-minutes/day = 12 arc-seconds/day (legacy ALP sthambana rule).
  static const double sthambanaSpeedDegPerDay = 0.2 / 60.0;

  static const List<String> planetOrder = <String>[
    'Sun',
    'Moon',
    'Mars',
    'Mercury',
    'Jupiter',
    'Venus',
    'Saturn',
    'Rahu',
  ];

  static const List<String> signNames = <String>[
    'Mesha',
    'Vrishabha',
    'Mithuna',
    'Karka',
    'Simha',
    'Kanya',
    'Tula',
    'Vrischika',
    'Dhanu',
    'Makara',
    'Kumbha',
    'Meena',
  ];

  static const Map<String, int> _searchDays = <String, int>{
    'Moon': 6,
    'Sun': 45,
    'Mercury': 90,
    'Venus': 90,
    'Mars': 180,
    'Jupiter': 500,
    'Saturn': 1200,
    'Rahu': 700,
  };

  /// No vakram / sthambana in ALP transit listing.
  static const Set<String> noVakramPlanets = <String>{
    'Sun',
    'Moon',
    'Rahu',
  };

  static const Map<String, int> _retroSearchDays = <String, int>{
    'Mercury': 160,
    'Venus': 700,
    'Mars': 900,
    'Jupiter': 500,
    'Saturn': 550,
  };

  static bool supportsVakram(String planetName) =>
      !noVakramPlanets.contains(planetName);

  Future<List<PlanetRasiTransit>> currentTransits({
    required DateTime moment,
    required EphemerisBirthInput place,
    List<String> planets = planetOrder,
  }) async {
    final results = <PlanetRasiTransit>[];
    for (final planet in planets) {
      results.add(
        await currentTransitForPlanet(
          planetName: planet,
          moment: moment,
          place: place,
        ),
      );
    }
    return results;
  }

  Future<PlanetRasiTransit> currentTransitForPlanet({
    required String planetName,
    required DateTime moment,
    required EphemerisBirthInput place,
  }) async {
    final position = await _positionAt(planetName, moment, place);
    final signIndex = _signIndex(position.longitude);
    final searchDays = _searchDays[planetName] ?? 120;

    final continuousStart = await _findEntryTime(
      planetName: planetName,
      signIndex: signIndex,
      atOrBefore: moment,
      place: place,
      maxLookbackDays: searchDays,
    );
    final continuousEnd = await _findExitTime(
      planetName: planetName,
      signIndex: signIndex,
      after: moment,
      place: place,
      maxLookaheadDays: searchDays,
    );

    if (continuousStart == null || continuousEnd == null) {
      throw StateError(
        'Could not resolve $planetName rasi window around $moment.',
      );
    }

    final occupation = await _expandSignOccupation(
      planetName: planetName,
      signIndex: signIndex,
      continuousStart: continuousStart,
      continuousEnd: continuousEnd,
      place: place,
      searchDays: searchDays,
    );

    final vakrams = supportsVakram(planetName)
        ? await _findAllFullyContainedRetros(
            planetName: planetName,
            transitStart: occupation.start,
            transitEnd: occupation.end,
            place: place,
          )
        : const <PlanetVakramPeriod>[];

    final sthambanas = <PlanetSthambanaPeriod>[];
    for (final vakram in vakrams) {
      final dToR = await _sthambanaWindowAround(
        planetName: planetName,
        station: vakram.start,
        place: place,
      );
      if (dToR != null) {
        sthambanas.add(
          PlanetSthambanaPeriod(
            directToRetro: true,
            start: dToR.$1,
            end: dToR.$2,
          ),
        );
      }
      final rToD = await _sthambanaWindowAround(
        planetName: planetName,
        station: vakram.end,
        place: place,
      );
      if (rToD != null) {
        sthambanas.add(
          PlanetSthambanaPeriod(
            directToRetro: false,
            start: rToD.$1,
            end: rToD.$2,
          ),
        );
      }
    }

    return PlanetRasiTransit(
      planetName: planetName,
      signName: signNames[signIndex],
      signIndex: signIndex,
      longitude: position.longitude,
      isRetrograde: position.isRetrograde,
      start: occupation.start,
      end: occupation.end,
      leaveToPreviousAsRetro:
          supportsVakram(planetName) ? occupation.leaveToPreviousAsRetro : null,
      reEntry: supportsVakram(planetName) ? occupation.reEntry : null,
      vakramPeriods: vakrams,
      sthambanaPeriods: sthambanas,
    );
  }

  Future<
      ({
        DateTime start,
        DateTime end,
        DateTime? leaveToPreviousAsRetro,
        DateTime? reEntry,
      })> _expandSignOccupation({
    required String planetName,
    required int signIndex,
    required DateTime continuousStart,
    required DateTime continuousEnd,
    required EphemerisBirthInput place,
    required int searchDays,
  }) async {
    var start = continuousStart;
    var end = continuousEnd;
    DateTime? leaveAsRetro;
    DateTime? reEntry;
    final previousSign = (signIndex + 11) % 12;

    final justBeforeStart =
        continuousStart.subtract(const Duration(minutes: 1));
    if (await _inSign(planetName, justBeforeStart, previousSign, place)) {
      // Normal forward entry also comes from previous sign — only treat as
      // re-entry when this sign was occupied earlier and left (vakram loop).
      final earlierExit = await _findExitTime(
        planetName: planetName,
        signIndex: signIndex,
        after: continuousStart.subtract(Duration(days: searchDays)),
        place: place,
        maxLookaheadDays: searchDays,
      );
      if (earlierExit != null && earlierExit.isBefore(continuousStart)) {
        leaveAsRetro = earlierExit;
        reEntry = continuousStart;
        final earlierStart = await _findEntryTime(
          planetName: planetName,
          signIndex: signIndex,
          atOrBefore: earlierExit.subtract(const Duration(minutes: 1)),
          place: place,
          maxLookbackDays: searchDays,
        );
        if (earlierStart != null) {
          start = earlierStart;
        }
      }
    }

    final justAfterEnd = continuousEnd.add(const Duration(minutes: 1));
    if (await _inSign(planetName, justAfterEnd, previousSign, place) &&
        await _isRetrograde(planetName, continuousEnd, place)) {
      leaveAsRetro ??= continuousEnd;
      final reEntered = await _findNextEntryAfter(
        planetName: planetName,
        signIndex: signIndex,
        after: continuousEnd,
        place: place,
        maxLookaheadDays: searchDays,
      );
      if (reEntered != null) {
        reEntry = reEntered;
        final finalExit = await _findExitTime(
          planetName: planetName,
          signIndex: signIndex,
          after: reEntered,
          place: place,
          maxLookaheadDays: searchDays,
        );
        if (finalExit != null) {
          end = finalExit;
        }
      }
    }

    return (
      start: start,
      end: end,
      leaveToPreviousAsRetro: leaveAsRetro,
      reEntry: reEntry,
    );
  }

  Future<DateTime?> _findNextEntryAfter({
    required String planetName,
    required int signIndex,
    required DateTime after,
    required EphemerisBirthInput place,
    required int maxLookaheadDays,
  }) async {
    final step = _coarseStepDays(maxLookaheadDays);
    var probe = after.add(Duration(days: step));
    final limit = after.add(Duration(days: maxLookaheadDays));
    var lastOut = after;
    while (probe.isBefore(limit) || probe.isAtSameMomentAs(limit)) {
      if (await _inSign(planetName, probe, signIndex, place)) {
        return _binarySearchFirstInSign(
          planetName: planetName,
          signIndex: signIndex,
          start: lastOut,
          end: probe,
          place: place,
        );
      }
      lastOut = probe;
      probe = probe.add(Duration(days: step));
    }
    return null;
  }

  Future<List<PlanetVakramPeriod>> _findAllFullyContainedRetros({
    required String planetName,
    required DateTime transitStart,
    required DateTime transitEnd,
    required EphemerisBirthInput place,
  }) async {
    final periods = <PlanetVakramPeriod>[];
    var cursor = transitStart;
    final searchDays = (_daysSpanned(transitStart, transitEnd) + 5).clamp(
      2,
      _retroSearchDays[planetName] ?? 400,
    );

    for (var attempt = 0; attempt < 12; attempt++) {
      if (!_isOnOrBefore(cursor, transitEnd)) {
        break;
      }
      final remainingDays = _daysSpanned(cursor, transitEnd) + 1;
      if (remainingDays <= 0) {
        break;
      }
      final forwardDays = remainingDays.clamp(1, searchDays);

      if (await _isRetrograde(planetName, cursor, place)) {
        final start = await _findStationLookingBack(
          planetName: planetName,
          from: cursor,
          place: place,
          maxDays: searchDays,
        );
        final end = await _findStationLookingForward(
          planetName: planetName,
          from: cursor,
          place: place,
          maxDays: forwardDays,
        );
        if (start == null || end == null) {
          break;
        }
        if (_isFullyInsideTransit(
          retroStart: start,
          retroEnd: end,
          transitStart: transitStart,
          transitEnd: transitEnd,
        )) {
          periods.add(PlanetVakramPeriod(start: start, end: end));
        }
        cursor = end.add(const Duration(minutes: 2));
        continue;
      }

      final start = await _findStationLookingForward(
        planetName: planetName,
        from: cursor,
        place: place,
        maxDays: forwardDays,
      );
      if (start == null || start.isAfter(transitEnd)) {
        break;
      }
      final end = await _findStationLookingForward(
        planetName: planetName,
        from: start.add(const Duration(minutes: 2)),
        place: place,
        maxDays: _daysSpanned(start, transitEnd) + 2,
      );
      if (end == null) {
        break;
      }
      if (_isFullyInsideTransit(
        retroStart: start,
        retroEnd: end,
        transitStart: transitStart,
        transitEnd: transitEnd,
      )) {
        periods.add(PlanetVakramPeriod(start: start, end: end));
        cursor = end.add(const Duration(minutes: 2));
        continue;
      }
      break;
    }

    return periods;
  }

  Future<(DateTime, DateTime)?> _sthambanaWindowAround({
    required String planetName,
    required DateTime station,
    required EphemerisBirthInput place,
  }) async {
    const maxHours = 96;
    var start = station;
    var end = station;

    for (var h = 1; h <= maxHours; h++) {
      final sample = station.subtract(Duration(hours: h));
      final speed = (await _positionAt(planetName, sample, place)).speedAbs;
      if (speed > sthambanaSpeedDegPerDay) {
        break;
      }
      start = sample;
    }
    for (var h = 1; h <= maxHours; h++) {
      final sample = station.add(Duration(hours: h));
      final speed = (await _positionAt(planetName, sample, place)).speedAbs;
      if (speed > sthambanaSpeedDegPerDay) {
        break;
      }
      end = sample;
    }

    start = await _refineSthambanaEdge(
      planetName: planetName,
      outside: start.subtract(const Duration(hours: 1)),
      inside: start,
      place: place,
    );
    end = await _refineSthambanaEdge(
      planetName: planetName,
      outside: end.add(const Duration(hours: 1)),
      inside: end,
      place: place,
    );

    if (!end.isAfter(start)) {
      return (station, station);
    }
    return (start, end);
  }

  Future<DateTime> _refineSthambanaEdge({
    required String planetName,
    required DateTime outside,
    required DateTime inside,
    required EphemerisBirthInput place,
  }) async {
    var low = outside.isBefore(inside) ? outside : inside;
    var high = outside.isBefore(inside) ? inside : outside;
    final wantLowOutside = outside.isBefore(inside);

    while (high.difference(low).inSeconds > 2) {
      final mid = low.add(
        Duration(microseconds: high.difference(low).inMicroseconds ~/ 2),
      );
      final slow = (await _positionAt(planetName, mid, place)).speedAbs <=
          sthambanaSpeedDegPerDay;
      if (wantLowOutside) {
        if (slow) {
          high = mid;
        } else {
          low = mid;
        }
      } else {
        if (slow) {
          low = mid;
        } else {
          high = mid;
        }
      }
    }
    return wantLowOutside ? high : low;
  }

  static bool _isFullyInsideTransit({
    required DateTime retroStart,
    required DateTime retroEnd,
    required DateTime transitStart,
    required DateTime transitEnd,
  }) {
    return _isOnOrAfter(retroStart, transitStart) &&
        _isOnOrBefore(retroEnd, transitEnd) &&
        !retroEnd.isBefore(retroStart);
  }

  static bool _isOnOrAfter(DateTime value, DateTime bound) {
    return value.isAfter(bound) || value.isAtSameMomentAs(bound);
  }

  static bool _isOnOrBefore(DateTime value, DateTime bound) {
    return value.isBefore(bound) || value.isAtSameMomentAs(bound);
  }

  static int _daysSpanned(DateTime from, DateTime to) {
    if (to.isBefore(from)) {
      return 0;
    }
    return to.difference(from).inDays;
  }

  Future<DateTime?> _findStationLookingBack({
    required String planetName,
    required DateTime from,
    required EphemerisBirthInput place,
    required int maxDays,
  }) async {
    final atFrom = await _isRetrograde(planetName, from, place);
    final stepDays = _coarseStepDays(maxDays);
    var prev = from;
    var probe = from.subtract(Duration(days: stepDays));
    final limit = from.subtract(Duration(days: maxDays));

    while (probe.isAfter(limit) || probe.isAtSameMomentAs(limit)) {
      final retro = await _isRetrograde(planetName, probe, place);
      if (retro != atFrom) {
        return _binarySearchStateFlip(
          planetName: planetName,
          start: probe,
          end: prev,
          place: place,
        );
      }
      prev = probe;
      probe = probe.subtract(Duration(days: stepDays));
    }

    final farther = limit.subtract(Duration(days: maxDays));
    final fartherRetro = await _isRetrograde(planetName, farther, place);
    if (fartherRetro == atFrom) {
      return null;
    }
    return _binarySearchStateFlip(
      planetName: planetName,
      start: farther,
      end: limit,
      place: place,
    );
  }

  Future<DateTime?> _findStationLookingForward({
    required String planetName,
    required DateTime from,
    required EphemerisBirthInput place,
    required int maxDays,
  }) async {
    final atFrom = await _isRetrograde(planetName, from, place);
    final stepDays = _coarseStepDays(maxDays);
    var prev = from;
    var probe = from.add(Duration(days: stepDays));
    final limit = from.add(Duration(days: maxDays));

    while (probe.isBefore(limit) || probe.isAtSameMomentAs(limit)) {
      final retro = await _isRetrograde(planetName, probe, place);
      if (retro != atFrom) {
        return _binarySearchStateFlip(
          planetName: planetName,
          start: prev,
          end: probe,
          place: place,
        );
      }
      prev = probe;
      probe = probe.add(Duration(days: stepDays));
    }

    final farther = limit.add(Duration(days: maxDays));
    final fartherRetro = await _isRetrograde(planetName, farther, place);
    if (fartherRetro == atFrom) {
      return null;
    }
    return _binarySearchStateFlip(
      planetName: planetName,
      start: limit,
      end: farther,
      place: place,
    );
  }

  Future<DateTime?> _binarySearchStateFlip({
    required String planetName,
    required DateTime start,
    required DateTime end,
    required EphemerisBirthInput place,
  }) async {
    var low = start;
    var high = end;
    if (low.isAfter(high)) {
      final swap = low;
      low = high;
      high = swap;
    }

    final lowRetro = await _isRetrograde(planetName, low, place);
    final highRetro = await _isRetrograde(planetName, high, place);
    if (lowRetro == highRetro) {
      return null;
    }

    while (high.difference(low).inSeconds > 2) {
      final mid = low.add(
        Duration(microseconds: high.difference(low).inMicroseconds ~/ 2),
      );
      final midRetro = await _isRetrograde(planetName, mid, place);
      if (midRetro == lowRetro) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return high;
  }

  Future<DateTime?> _findEntryTime({
    required String planetName,
    required int signIndex,
    required DateTime atOrBefore,
    required EphemerisBirthInput place,
    required int maxLookbackDays,
  }) async {
    var high = atOrBefore;
    if (!await _inSign(planetName, high, signIndex, place)) {
      return null;
    }

    var low = high.subtract(Duration(days: maxLookbackDays));
    final stepDays = _coarseStepDays(maxLookbackDays);
    var probe = high.subtract(Duration(days: stepDays));
    while (probe.isAfter(low) || probe.isAtSameMomentAs(low)) {
      if (!await _inSign(planetName, probe, signIndex, place)) {
        low = probe;
        break;
      }
      high = probe;
      probe = probe.subtract(Duration(days: stepDays));
    }

    if (await _inSign(planetName, low, signIndex, place)) {
      final farther = low.subtract(Duration(days: maxLookbackDays));
      if (await _inSign(planetName, farther, signIndex, place)) {
        return null;
      }
      low = farther;
    }

    return _binarySearchFirstInSign(
      planetName: planetName,
      signIndex: signIndex,
      start: low,
      end: high.isBefore(atOrBefore) ? atOrBefore : high,
      place: place,
    );
  }

  Future<DateTime?> _findExitTime({
    required String planetName,
    required int signIndex,
    required DateTime after,
    required EphemerisBirthInput place,
    required int maxLookaheadDays,
  }) async {
    var low = after;
    if (!await _inSign(planetName, low, signIndex, place)) {
      return null;
    }

    var high = low.add(Duration(days: maxLookaheadDays));
    final stepDays = _coarseStepDays(maxLookaheadDays);
    var probe = low.add(Duration(days: stepDays));
    while (probe.isBefore(high) || probe.isAtSameMomentAs(high)) {
      if (!await _inSign(planetName, probe, signIndex, place)) {
        high = probe;
        break;
      }
      low = probe;
      probe = probe.add(Duration(days: stepDays));
    }

    if (await _inSign(planetName, high, signIndex, place)) {
      final farther = high.add(Duration(days: maxLookaheadDays));
      if (await _inSign(planetName, farther, signIndex, place)) {
        return null;
      }
      high = farther;
    }

    return _binarySearchFirstOutOfSign(
      planetName: planetName,
      signIndex: signIndex,
      start: low,
      end: high,
      place: place,
    );
  }

  Future<DateTime?> _binarySearchFirstInSign({
    required String planetName,
    required int signIndex,
    required DateTime start,
    required DateTime end,
    required EphemerisBirthInput place,
  }) async {
    var low = start;
    var high = end;
    if (await _inSign(planetName, low, signIndex, place)) {
      return null;
    }
    if (!await _inSign(planetName, high, signIndex, place)) {
      return null;
    }

    while (high.difference(low).inSeconds > 2) {
      final mid = low.add(
        Duration(microseconds: high.difference(low).inMicroseconds ~/ 2),
      );
      if (await _inSign(planetName, mid, signIndex, place)) {
        high = mid;
      } else {
        low = mid;
      }
    }
    return high;
  }

  Future<DateTime?> _binarySearchFirstOutOfSign({
    required String planetName,
    required int signIndex,
    required DateTime start,
    required DateTime end,
    required EphemerisBirthInput place,
  }) async {
    var low = start;
    var high = end;
    if (!await _inSign(planetName, low, signIndex, place)) {
      return null;
    }
    if (await _inSign(planetName, high, signIndex, place)) {
      return null;
    }

    while (high.difference(low).inSeconds > 2) {
      final mid = low.add(
        Duration(microseconds: high.difference(low).inMicroseconds ~/ 2),
      );
      if (await _inSign(planetName, mid, signIndex, place)) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return high;
  }

  Future<bool> _inSign(
    String planetName,
    DateTime sample,
    int signIndex,
    EphemerisBirthInput place,
  ) async {
    final position = await _positionAt(planetName, sample, place);
    return _signIndex(position.longitude) == signIndex;
  }

  Future<bool> _isRetrograde(
    String planetName,
    DateTime sample,
    EphemerisBirthInput place,
  ) async {
    final position = await _positionAt(planetName, sample, place);
    return position.isRetrograde;
  }

  Future<({double longitude, bool isRetrograde, double speedAbs})>
      _positionAt(
    String planetName,
    DateTime local,
    EphemerisBirthInput place,
  ) async {
    final position = await _ephemeris.calculatePlanetPosition(
      _inputAt(local, place),
      planetName: planetName,
      siderealMode: siderealMode,
      useTrueNode: useTrueNode,
    );
    return (
      longitude: position.longitude,
      isRetrograde: position.isRetrograde,
      speedAbs: position.speedDegreesPerDay.abs(),
    );
  }

  EphemerisBirthInput _inputAt(DateTime local, EphemerisBirthInput place) {
    return EphemerisBirthInput(
      dateOfBirth: DateTime(local.year, local.month, local.day),
      timeOfBirthHour: local.hour,
      timeOfBirthMinute: local.minute,
      timeOfBirthSecond: local.second,
      latitude: place.latitude,
      longitude: place.longitude,
      timezone: place.timezone,
      timezoneOffsetHours: place.resolvedTimezoneOffsetHours,
    );
  }

  static int _signIndex(double longitude) {
    var value = longitude % 360;
    if (value < 0) {
      value += 360;
    }
    return (value / 30).floor() % 12;
  }

  static int _coarseStepDays(int spanDays) {
    if (spanDays <= 10) {
      return 1;
    }
    if (spanDays <= 60) {
      return 2;
    }
    if (spanDays <= 200) {
      return 5;
    }
    return 10;
  }
}
