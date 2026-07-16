import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/engine/models/antardasha_timeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/dasha_timeline.dart';
import 'package:alp_mobile_app/features/horoscope/engine/models/mahadasha.dart';
import 'package:alp_mobile_app/features/horoscope/engine/services/vimshottari_antardasha_engine.dart';
import 'package:alp_mobile_app/features/horoscope/engine/validators/antardasha_validator.dart';

void main() {
  group('VimshottariAntardashaEngine', () {
    const engine = VimshottariAntardashaEngine();

    test('generates nine antardashas for each mahadasha', () {
      final timeline = DashaTimeline(
        mahadashas: [
          Mahadasha(
            lord: 'Sun',
            startAt: DateTime(1990, 5, 15, 10, 30),
            endAt: DateTime(1994, 11, 1),
            durationYears: 4.57,
          ),
          Mahadasha(
            lord: 'Moon',
            startAt: DateTime(1994, 11, 1),
            endAt: DateTime(2004, 11, 1),
            durationYears: 10,
          ),
        ],
      );

      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2000, 1, 1),
      );

      expect(result.periods, hasLength(2));
      expect(result.periods.first.antardashas, hasLength(9));
      expect(result.periods.first.antardashas.first.lord, 'Sun');
      expect(
        result.periods.first.antardashas.first.pratyantardashas,
        hasLength(9),
      );
      expect(
        result.periods.first.antardashas.first.pratyantardashas.first.sookshmadashas,
        hasLength(9),
      );
      expect(
        result.periods.first.antardashas.first.pratyantardashas.first
            .sookshmadashas.first.pranadashas,
        hasLength(9),
      );
      expect(result.periods.first.antardashas.last.endAt, timeline.mahadashas.first.endAt);
      expect(result.periods.last.antardashas.first.lord, 'Moon');
    });

    test('resolves Jupiter/Moon antardasha around reference window', () {
      final jupiterMahadasha = Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19, 23, 6, 11),
        endAt: DateTime(2029, 12, 19, 21, 38, 17),
        durationYears: 16,
      );
      final timeline = DashaTimeline(mahadashas: [jupiterMahadasha]);
      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2025, 4, 20, 10, 3, 55),
      );

      final current = engine.currentAntardasha(
        timeline: result,
        referenceDate: DateTime(2025, 5, 1),
      );

      expect(current.mahadashaLord, 'Jupiter');
      expect(current.lord, 'Moon');
      expect(
        current.startAt.isBefore(DateTime(2025, 5, 2)),
        isTrue,
      );
      expect(
        current.endAt.isAfter(DateTime(2025, 4, 30)),
        isTrue,
      );
    });

    test('matches Venus pratyantardasha window under Jupiter/Moon', () {
      final jupiterMahadasha = Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19, 23, 6, 11),
        endAt: DateTime(2029, 12, 19, 21, 38, 17),
        durationYears: 16,
      );
      final timeline = DashaTimeline(mahadashas: [jupiterMahadasha]);
      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2026, 5, 15),
      );

      final moonAd = result.periods.first.antardashas
          .firstWhere((ad) => ad.lord == 'Moon');
      final venusPd = moonAd.pratyantardashas
          .firstWhere((pd) => pd.lord == 'Venus');

      final referencePdStart = DateTime(2026, 5, 6, 21, 34, 11);
      final referencePdEnd = DateTime(2026, 7, 27, 1, 32, 58);
      final referenceSookshmaEnd = DateTime(2026, 5, 20, 10, 13, 59);

      expect(
        venusPd.startAt.difference(referencePdStart).inSeconds.abs(),
        lessThan(2),
      );
      expect(
        venusPd.endAt.difference(referencePdEnd).inSeconds.abs(),
        lessThan(2),
      );

      final venusSookshma = venusPd.sookshmadashas
          .firstWhere((sk) => sk.lord == 'Venus');
      expect(
        venusSookshma.startAt,
        venusPd.startAt,
      );
      expect(
        venusSookshma.endAt.difference(referenceSookshmaEnd).inSeconds.abs(),
        lessThan(2),
      );
    });

    test('resolves pratyantardasha within active Jupiter/Moon period', () {
      final jupiterMahadasha = Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19, 23, 6, 11),
        endAt: DateTime(2029, 12, 19, 21, 38, 17),
        durationYears: 16,
      );
      final timeline = DashaTimeline(mahadashas: [jupiterMahadasha]);
      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2025, 5, 1),
      );

      final current = engine.currentPratyantardasha(
        timeline: result,
        referenceDate: DateTime(2025, 5, 1),
      );

      expect(current.mahadashaLord, 'Jupiter');
      expect(current.antardashaLord, 'Moon');
      expect(current.lord, isNotEmpty);
      expect(current.pathLabel, startsWith('Jupiter/Moon/'));
    });

    test('dasha hierarchy passes structural validation', () {
      final timeline = DashaTimeline(
        mahadashas: [
          Mahadasha(
            lord: 'Rahu',
            startAt: DateTime(2018, 1, 1),
            endAt: DateTime(2036, 1, 1),
            durationYears: 18,
          ),
        ],
      );

      final antardashaTimeline = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2025, 1, 1),
      );
      final validation = AntardashaValidator.validate(antardashaTimeline);

      expect(validation.isValid, isTrue, reason: validation.issues.join('\n'));
      expect(antardashaTimeline.allPratyantardashas, hasLength(81));
      expect(antardashaTimeline.allSookshmadashas, hasLength(729));
      expect(antardashaTimeline.allPranadashas, hasLength(6561));
    });

    test('resolves prana within active sookshma period', () {
      final jupiterMahadasha = Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19, 23, 6, 11),
        endAt: DateTime(2029, 12, 19, 21, 38, 17),
        durationYears: 16,
      );
      final timeline = DashaTimeline(mahadashas: [jupiterMahadasha]);
      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2026, 5, 10, 12),
      );

      final current = engine.currentPranadasha(
        timeline: result,
        referenceDate: DateTime(2026, 5, 10, 12),
      );

      expect(current.mahadashaLord, 'Jupiter');
      expect(current.pathLabel.split('/'), hasLength(5));
    });

    test('resolves sookshma within active pratyantardasha', () {
      final jupiterMahadasha = Mahadasha(
        lord: 'Jupiter',
        startAt: DateTime(2013, 12, 19, 23, 6, 11),
        endAt: DateTime(2029, 12, 19, 21, 38, 17),
        durationYears: 16,
      );
      final timeline = DashaTimeline(mahadashas: [jupiterMahadasha]);
      final result = engine.generate(
        timeline: timeline,
        referenceDate: DateTime(2026, 5, 10),
      );

      final current = engine.currentSookshmadasha(
        timeline: result,
        referenceDate: DateTime(2026, 5, 10),
      );

      expect(current.mahadashaLord, 'Jupiter');
      expect(current.pathLabel.split('/'), hasLength(4));
    });
  });

  group('AntardashaValidator', () {
    test('accepts empty timeline', () {
      const invalidTimeline = AntardashaTimeline(periods: []);
      final validation = AntardashaValidator.validate(invalidTimeline);

      expect(validation.isValid, isTrue);
      expect(validation.issues, isEmpty);
    });
  });
}
