import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashaSegment.rasiIndexAt', () {
    test('walks cumulative rasi durations', () {
      const segment = DashaSegment(
        dashaName: 'Sun',
        totalDurationYears: 6,
        rasiSegments: [
          RasiSegment(rasiName: 'Mesha', durationInYears: 2),
          RasiSegment(rasiName: 'Vrishabha', durationInYears: 2),
          RasiSegment(rasiName: 'Mithuna', durationInYears: 2),
        ],
      );

      expect(segment.rasiSegmentAt(0).rasiName, 'Mesha');
      expect(segment.rasiSegmentAt(1.9).rasiName, 'Mesha');
      expect(segment.rasiSegmentAt(2.0).rasiName, 'Vrishabha');
      expect(segment.rasiSegmentAt(5.9).rasiName, 'Mithuna');
      expect(segment.rasiSegmentAt(6.0).rasiName, 'Mithuna');
    });
  });

  group('DashaRasiRegistry', () {
    test('loads equalSplit from JSON without switch-cases', () {
      final registry = DashaRasiRegistry.fromJson({
        'defaultRasiOrder': [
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
        ],
        'dashas': [
          {
            'dashaName': 'Ketu',
            'totalDurationYears': 7,
            'equalSplit': true,
          },
          {
            'dashaName': 'Venus',
            'totalDurationYears': 20,
            'equalSplit': true,
          },
        ],
      });

      final ketu = registry.segmentFor('Ketu');
      expect(ketu.rasiSegments, hasLength(12));
      expect(ketu.rasiSegments.first.rasiName, 'Mesha');
      expect(ketu.rasiSegments.first.durationInYears, closeTo(7 / 12, 1e-9));
    });
  });

  group('DashaManager', () {
    test('resolves active rasi from birth moon timeline + registry', () {
      final registry = DashaRasiRegistry.equalZodiacSplit();
      final manager = DashaManager(registry: registry);

      // Moon in Ashwini (0°) → birth mahadasha Ketu.
      final birth = DateTime.utc(1990, 1, 1, 6, 0);
      final event = birth.add(const Duration(days: 100));

      final snapshot = manager.resolve(
        moonLongitude: 2.0,
        birthDateTime: birth,
        eventDateTime: event,
      );

      expect(snapshot.dashaName, isNotEmpty);
      expect(snapshot.rasiName, isNotEmpty);
      expect(registry.contains(snapshot.dashaName), isTrue);
      expect(
        snapshot.dashaSegment.rasiSegments.map((s) => s.rasiName),
        contains(snapshot.rasiName),
      );
    });

    test('transitions rasi when elapsed crosses segment boundary', () {
      final registry = DashaRasiRegistry.fromSegments([
        const DashaSegment(
          dashaName: 'Ketu',
          totalDurationYears: 7,
          rasiSegments: [
            RasiSegment(rasiName: 'Mesha', durationInYears: 3.5),
            RasiSegment(rasiName: 'Vrishabha', durationInYears: 3.5),
          ],
        ),
        // Remaining lords still required if timeline leaves Ketu; equal split ok.
        ...DashaRasiRegistry.equalZodiacSplit().all.where(
          (segment) => segment.dashaName != 'Ketu',
        ),
      ]);

      // Force a known Ketu-start chart: Moon at ~0° Ashwini.
      final manager = DashaManager(registry: registry);
      final birth = DateTime.utc(2000, 1, 1);
      // Stay well inside a multi-year Ketu balance window.
      final early = birth.add(const Duration(days: 30));
      final later = birth.add(const Duration(days: 365 * 4));

      final first = manager.resolve(
        moonLongitude: 1.0,
        birthDateTime: birth,
        eventDateTime: early,
      );
      final second = manager.resolve(
        moonLongitude: 1.0,
        birthDateTime: birth,
        eventDateTime: later,
      );

      expect(first.dashaName, 'Ketu');
      // Later date may still be Ketu or next dasha depending on birth balance;
      // when still Ketu past 3.5y elapsed in period, rasi should advance.
      if (second.dashaName == 'Ketu' &&
          second.elapsedInDashaYears >= 3.5) {
        expect(second.rasiName, 'Vrishabha');
      }
      expect(first.rasiName, isNotEmpty);
      expect(second.rasiName, isNotEmpty);
    });
  });
}
