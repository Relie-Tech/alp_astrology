import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/calculators/implementations/lagnam_calculator_impl.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/engine_calculation_request.dart';
import 'package:alp_mobile_app/features/horoscope/engine/pipeline/horoscope_calculation_pipeline.dart';
import 'fakes/fake_calculators.dart';

void main() {
  group('HoroscopeCalculationPipeline', () {
    final request = EngineCalculationRequest(
      clientId: '1',
      clientName: 'Ravi',
      dateOfBirth: DateTime(1990, 5, 15),
      timeOfBirth: DateTime(2000, 1, 1, 10, 30),
      birthPlace: 'Chennai, Tamil Nadu, India',
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    test('production pipeline returns planet positions', () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      final pipeline = HoroscopeCalculationPipeline.production();
      final output = await pipeline.execute(request);

      expect(output.lagnam.signName, isNotEmpty);
      expect(output.lagnam.degree, isNotNull);
      expect(output.nakshatra.name, 'Uttara Ashadha');
      expect(output.nakshatra.pada, 1);
      expect(output.navamsa.positions, hasLength(10));
      expect(output.navamsa.positions.first.bodyName, 'Sun');
      expect(output.navamsaChart.houses, hasLength(12));
      expect(output.navamsaChart.houses.first.hasLagna, isTrue);
      expect(output.rasiChart.houses, hasLength(12));
      expect(output.rasiChart.houses.first.occupants, contains('Lagna'));
      expect(output.planets.positions, hasLength(9));
      expect(output.planets.positions.first.planetName, 'Sun');
    });

    test('executes calculators in defined sequence', () async {
      final lagnam = FakeLagnamCalculator();
      final planets = FakePlanetPositionCalculator();
      final navamsa = FakeNavamsaCalculator();
      final nakshatra = FakeNakshatraCalculator();
      final dasha = FakeDashaCalculator();

      final pipeline = HoroscopeCalculationPipeline(
        lagnamCalculator: lagnam,
        planetPositionCalculator: planets,
        navamsaCalculator: navamsa,
        nakshatraCalculator: nakshatra,
        dashaCalculator: dasha,
      );

      final output = await pipeline.execute(request);

      expect(lagnam.callCount, 1);
      expect(planets.callCount, 1);
      expect(navamsa.callCount, 1);
      expect(nakshatra.callCount, 1);
      expect(dasha.callCount, 1);
      expect(planets.receivedLagnam?.signName, 'Mesha');
      expect(output.lagnam.signName, 'Mesha');
      expect(output.nakshatra.name, 'FakeNakshatra');
      expect(output.dasha.currentDashaLord, 'Ketu');
      expect(output.dasha.balanceAtBirth.lord, 'Ketu');
      expect(output.dasha.timeline.mahadashas, hasLength(1));
    });
  });
}
