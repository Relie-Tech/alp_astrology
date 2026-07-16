import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';
import 'horoscope_alp_boundary_provider.dart';

/// Cache key for AB calculation at a horoscope event instant.
@immutable
class HoroscopeAbQuery {
  const HoroscopeAbQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.birthLagnaLongitude,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final double birthLagnaLongitude;

  HoroscopeAlpBoundaryQuery get _boundaryQuery => HoroscopeAlpBoundaryQuery(
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        birthLagnaLongitude: birthLagnaLongitude,
      );

  @override
  bool operator ==(Object other) {
    return other is HoroscopeAbQuery &&
        other.birthDetails == birthDetails &&
        other.birthLagnaLongitude == birthLagnaLongitude &&
        other.eventMoment.year == eventMoment.year &&
        other.eventMoment.month == eventMoment.month &&
        other.eventMoment.day == eventMoment.day &&
        other.eventMoment.hour == eventMoment.hour &&
        other.eventMoment.minute == eventMoment.minute &&
        other.eventMoment.second == eventMoment.second;
  }

  @override
  int get hashCode => Object.hash(
        birthDetails,
        birthLagnaLongitude,
        eventMoment.year,
        eventMoment.month,
        eventMoment.day,
        eventMoment.hour,
        eventMoment.minute,
        eventMoment.second,
      );
}

/// Active AB slot and longitude for [query.eventMoment].
final horoscopeAbProvider =
    Provider.family<AlpAbResult, HoroscopeAbQuery>((ref, query) {
  const engine = AlpAbEngine();
  final alpWindow = ref.watch(horoscopeAlpBoundaryProvider(query._boundaryQuery));

  return engine.calculate(
    alpWindow: alpWindow,
    birthLagnaLongitude: query.birthLagnaLongitude,
    birthDateTime: query.birthDetails.dateTimeOfBirth,
    eventLocalDateTime: query.eventMoment,
  );
});
