import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/horoscope/domain/entities/birth_details.dart';
import 'package:alp_mobile_app/features/horoscope/engine/adapters/engine_adapter.dart';
import 'package:alp_mobile_app/features/horoscope/engine/engines/real_astrology_engine.dart';
import 'package:alp_mobile_app/features/horoscope/engine/factory/engine_factory.dart';
import 'package:alp_mobile_app/features/horoscope/engine/factory/engine_type.dart';
import 'package:alp_mobile_app/features/horoscope/engine/pipeline/calculation_pipeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/pipeline/horoscope_calculation_pipeline.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/providers/engine_provider.dart';
import 'engine/fakes/fake_calculators.dart';

void main() {
  const adapter = EngineAdapter();

  HoroscopeCalculationPipeline buildFakePipeline() {
    return HoroscopeCalculationPipeline(
      lagnamCalculator: FakeLagnamCalculator(),
      planetPositionCalculator: FakePlanetPositionCalculator(),
      navamsaCalculator: FakeNavamsaCalculator(),
      nakshatraCalculator: FakeNakshatraCalculator(),
      dashaCalculator: FakeDashaCalculator(),
    );
  }

  CalculationPipeline buildUiPipeline() {
    return CalculationPipeline(
      engine: RealAstrologyEngine(
        pipeline: buildFakePipeline(),
        adapter: adapter,
      ),
      adapter: adapter,
    );
  }

  test('CalculationPipeline maps structured engine output to UI model', () async {
    final birthDetails = BirthDetails(
      clientId: '1',
      name: 'Ravi',
      gender: ClientGender.male,
      dateOfBirth: DateTime(1990, 5, 15),
      timeOfBirth: DateTime(2000, 1, 1, 10, 30),
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      timezone: 'Asia/Kolkata',
    );

    final result = await buildUiPipeline().execute(birthDetails);

    expect(result.clientName, 'Ravi');
    expect(result.birthPlace, 'Chennai, Tamil Nadu, India');
    expect(result.lagnam, 'Mesha');
    expect(result.nakshatra, 'FakeNakshatra');
    expect(result.dashaResult.currentMahadasha.lord, isNotEmpty);
  });

  test('EngineFactory creates RealAstrologyEngine', () {
    const factory = EngineFactory();
    final engine = factory.create(
      type: EngineType.real,
      pipeline: buildFakePipeline(),
    );

    expect(engine, isA<RealAstrologyEngine>());
  });

  test('production pipeline returns planet positions via provider', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final birthDetails = BirthDetails(
      clientId: '1',
      name: 'Priya',
      gender: ClientGender.female,
      dateOfBirth: DateTime(1992, 1, 1),
      timeOfBirth: DateTime(2000, 1, 1, 8, 0),
      country: 'India',
      state: 'Kerala',
      city: 'Kochi',
      latitude: 9.9312,
      longitude: 76.2673,
      timezone: 'Asia/Kolkata',
    );

    final result = await container.read(horoscopeResultProvider(birthDetails).future);

    expect(result.planetResult.positions, hasLength(9));
    expect(result.lagnam, isNotEmpty);
    expect(result.ascendantDegree, isNotNull);
    expect(result.ascendantRasi, isNotEmpty);
    expect(result.lagnamName, isNotEmpty);
    expect(result.nakshatra, isNotEmpty);
    expect(result.nakshatraPada, isNotNull);
    expect(result.nakshatraLabel, contains('Pada'));
    expect(result.dashaResult.balanceAtBirth.lord, isNotEmpty);
    expect(result.dashaResult.timeline.mahadashas, hasLength(18));
    expect(result.currentMahadashaLord, isNotEmpty);
    expect(result.navamsaResult.positions, hasLength(10));
    expect(result.navamsaChart.houses, hasLength(12));
    expect(result.navamsaChart.lagnaHouseNumber, 1);
    expect(result.navamsaChart.houses.first.hasLagna, isTrue);
    expect(result.rasiChart.houses, hasLength(12));
    expect(result.rasiChart.lagnaHouseNumber, 1);
    expect(result.rasiChart.houses.first.hasLagna, isTrue);
  });
}
