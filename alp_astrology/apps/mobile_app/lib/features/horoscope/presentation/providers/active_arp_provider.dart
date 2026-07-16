import 'dart:convert';

import 'package:alp_engine/alp_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';

const _dashaRasiMapAsset = 'assets/data/arp/dasha_rasi_map.json';

/// Loads [DashaRasiRegistry] from JSON once per app session.
final dashaRasiRegistryProvider = FutureProvider<DashaRasiRegistry>((ref) async {
  final raw = await rootBundle.loadString(_dashaRasiMapAsset);
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('dasha_rasi_map.json root must be an object.');
  }
  return DashaRasiRegistry.fromJson(decoded);
});

/// Query key for Actively Running Planet resolution.
@immutable
class ActiveArpQuery {
  const ActiveArpQuery({
    required this.birthDetails,
    required this.eventMoment,
    required this.birthMoonLongitude,
  });

  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final double birthMoonLongitude;

  @override
  bool operator ==(Object other) {
    return other is ActiveArpQuery &&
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

/// Resolves ARP rasi from Vimshottari timing + JSON rasi registry.
final activeArpProvider =
    FutureProvider.family<ActiveArpSnapshot, ActiveArpQuery>((ref, query) async {
  final registry = await ref.watch(dashaRasiRegistryProvider.future);
  final manager = DashaManager(registry: registry);
  return manager.resolve(
    moonLongitude: query.birthMoonLongitude,
    birthDateTime: query.birthDetails.dateTimeOfBirth,
    eventDateTime: query.eventMoment,
  );
});
