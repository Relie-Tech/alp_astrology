import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';

/// Cache key for ALP boundary calculation at a horoscope event instant.
@immutable
class HoroscopeAlpBoundaryQuery {
  const HoroscopeAlpBoundaryQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.birthLagnaLongitude,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final double birthLagnaLongitude;

  @override
  bool operator ==(Object other) {
    return other is HoroscopeAlpBoundaryQuery &&
        other.birthDetails == birthDetails &&
        other.birthLagnaLongitude == birthLagnaLongitude &&
        other.eventMoment.millisecondsSinceEpoch ==
            eventMoment.millisecondsSinceEpoch;
  }

  @override
  int get hashCode => Object.hash(
        birthDetails,
        birthLagnaLongitude,
        eventMoment.millisecondsSinceEpoch,
      );
}

/// Active ALP pada / rashi epoch for [query.eventMoment].
///
/// Uses [AlpLinearBoundaryTimeEngine] (legacy 48m42s/vikalai clock) for boundary
/// start/end times — matches old ALP app pada period clocks.
final horoscopeAlpBoundaryProvider =
    Provider.family<AlpTimeWindow, HoroscopeAlpBoundaryQuery>((ref, query) {
  const engine = AlpLinearBoundaryTimeEngine();
  return engine.calculateBoundariesSync(
    birthLagnaLongitude: query.birthLagnaLongitude,
    birthDateTime: query.birthDetails.dateTimeOfBirth,
    eventLocalDateTime: query.eventMoment,
  );
});
