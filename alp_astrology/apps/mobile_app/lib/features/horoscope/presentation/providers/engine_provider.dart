import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../../engine/adapters/engine_adapter.dart';
import '../../engine/contracts/astrology_engine.dart';
import '../../engine/factory/engine_factory.dart';
import '../../engine/factory/engine_type.dart';
import '../../engine/services/ayanamsa_preference_service.dart';
import '../../engine/pipeline/calculation_pipeline.dart';
import '../../engine/pipeline/horoscope_calculation_pipeline.dart';
import '../../engine/services/horoscope_event_updater.dart';

/// Active engine implementation type.
final engineTypeProvider = Provider<EngineType>(
  (ref) => EngineType.real,
);

/// Shared [EngineAdapter] instance.
final engineAdapterProvider = Provider<EngineAdapter>(
  (ref) => const EngineAdapter(),
);

/// Shared [EngineFactory] instance.
final engineFactoryProvider = Provider<EngineFactory>(
  (ref) => const EngineFactory(),
);

/// User ayanamsa preference for horoscope Swiss Ephemeris calculations.
final ayanamsaPreferenceServiceProvider =
    Provider<AyanamsaPreferenceService>(
  (ref) => AppAyanamsaPreferenceService(),
);

/// Production horoscope calculator pipeline.
final horoscopeCalculationPipelineProvider =
    Provider<HoroscopeCalculationPipeline>(
  (ref) => HoroscopeCalculationPipeline.production(
    ayanamsaPreferenceService: ref.watch(ayanamsaPreferenceServiceProvider),
  ),
);

/// Injected astrology engine implementation.
final astrologyEngineProvider = Provider<AstrologyEngine>((ref) {
  final factory = ref.watch(engineFactoryProvider);
  final type = ref.watch(engineTypeProvider);

  return factory.create(
    type: type,
    adapter: ref.watch(engineAdapterProvider),
    pipeline: ref.watch(horoscopeCalculationPipelineProvider),
  );
});

/// Horoscope calculation pipeline used by the UI layer.
final calculationPipelineProvider = Provider<CalculationPipeline>((ref) {
  return CalculationPipeline(
    engine: ref.watch(astrologyEngineProvider),
    adapter: ref.watch(engineAdapterProvider),
  );
});

/// Horoscope result for [birthDetails] via [CalculationPipeline].
final horoscopeResultProvider =
    FutureProvider.family<HoroscopeResult, BirthDetails>(
  (ref, birthDetails) {
    return ref.read(calculationPipelineProvider).execute(birthDetails);
  },
);

/// Birth place + event instant for dasha exploration at a reference date.
@immutable
class HoroscopeEventQuery {
  const HoroscopeEventQuery({
    required this.base,
    required this.eventMoment,
  });

  final BirthDetails base;
  final DateTime eventMoment;

  BirthDetails get eventDetails => base.withDashaReferenceMoment(eventMoment);

  @override
  bool operator ==(Object other) {
    return other is HoroscopeEventQuery &&
        other.base == base &&
        other.eventMoment.year == eventMoment.year &&
        other.eventMoment.month == eventMoment.month &&
        other.eventMoment.day == eventMoment.day &&
        other.eventMoment.hour == eventMoment.hour &&
        other.eventMoment.minute == eventMoment.minute &&
        other.eventMoment.second == eventMoment.second;
  }

  @override
  int get hashCode => Object.hash(
        base,
        eventMoment.year,
        eventMoment.month,
        eventMoment.day,
        eventMoment.hour,
        eventMoment.minute,
        eventMoment.second,
      );
}

/// Fast Vimshottari refresh for event-moment navigation (no ephemeris).
final horoscopeEventUpdaterProvider = Provider<HoroscopeEventUpdater>(
  (ref) => const HoroscopeEventUpdater(),
);

/// Horoscope with dasha recalculated for [query.eventMoment].
final horoscopeEventResultProvider =
    FutureProvider.family<HoroscopeResult, HoroscopeEventQuery>(
  (ref, query) async {
    final base = await ref.watch(horoscopeResultProvider(query.base).future);
    return ref.read(horoscopeEventUpdaterProvider).applyEventMoment(
          base: base,
          birthDetails: query.base,
          eventMoment: query.eventMoment,
        );
  },
);
