import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';

/// Cache key for ARP calculation at a horoscope event instant.
@immutable
class HoroscopeArpQuery {
  const HoroscopeArpQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.birthMoonLongitude,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final double birthMoonLongitude;

  @override
  bool operator ==(Object other) {
    return other is HoroscopeArpQuery &&
        other.birthDetails == birthDetails &&
        other.birthMoonLongitude == birthMoonLongitude &&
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
        birthMoonLongitude,
        eventMoment.year,
        eventMoment.month,
        eventMoment.day,
        eventMoment.hour,
        eventMoment.minute,
        eventMoment.second,
      );
}

/// ARP longitude for [query.eventMoment].
final horoscopeArpProvider =
    Provider.family<AlpArpResult, HoroscopeArpQuery>((ref, query) {
  const engine = AlpArpEngine();
  return engine.calculate(
    birthMoonLongitude: query.birthMoonLongitude,
    birthDateTime: query.birthDetails.dateTimeOfBirth,
    eventLocalDateTime: query.eventMoment,
  );
});
