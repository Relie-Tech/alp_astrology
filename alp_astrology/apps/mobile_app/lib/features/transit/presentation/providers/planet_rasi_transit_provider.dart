import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../panchangam/presentation/mappers/panchangam_transit_mapper.dart';
import '../../../panchangam/presentation/providers/panchangam_hora_provider.dart';
import '../../../horoscope/presentation/providers/engine_provider.dart';

/// Snapshot used by Transit Data page + per-planet prev/next navigation.
class PlanetRasiTransitSnapshot {
  const PlanetRasiTransitSnapshot({
    required this.moment,
    required this.place,
    required this.rows,
  });

  final DateTime moment;
  final EphemerisBirthInput place;
  final List<PlanetRasiTransit> rows;
}

final planetRasiTransitServiceProvider = Provider<PlanetRasiTransitService>(
  (ref) {
    final ayanamsaService = ref.watch(ayanamsaPreferenceServiceProvider);
    return PlanetRasiTransitService(
      ref.watch(swissEphemerisServiceProvider),
      siderealMode: ayanamsaService.selectedSiderealMode,
      useTrueNode: ayanamsaService.useTrueLunarNode,
    );
  },
);

/// Current Sun→Rahu rasi transit windows at local now (Chennai reference).
final planetRasiTransitProvider =
    FutureProvider.autoDispose<PlanetRasiTransitSnapshot>((ref) async {
  final service = ref.watch(planetRasiTransitServiceProvider);
  final now = DateTime.now();
  final place = EphemerisBirthInput(
    dateOfBirth: DateTime(now.year, now.month, now.day),
    timeOfBirthHour: now.hour,
    timeOfBirthMinute: now.minute,
    timeOfBirthSecond: now.second,
    latitude: PanchangamTransitMapper.defaultLatitude,
    longitude: PanchangamTransitMapper.defaultLongitude,
    timezone: PanchangamTransitMapper.defaultTimezone,
  );
  final rows = await service.currentTransits(moment: now, place: place);
  return PlanetRasiTransitSnapshot(
    moment: now,
    place: place,
    rows: rows,
  );
});
