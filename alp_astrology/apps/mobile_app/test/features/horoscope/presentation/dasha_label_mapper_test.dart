import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/horoscope/presentation/mappers/dasha_label_mapper.dart';

void main() {
  group('DashaLabelMapper', () {
    test('formats Tamil mahadasha and antardasha labels', () {
      expect(
        DashaLabelMapper.segmentLabel(
          lord: 'Moon',
          useTamil: true,
        ),
        'சந்',
      );
      expect(
        DashaLabelMapper.currentPathSegments(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Venus',
          sookshmaLord: 'Rahu',
          pranaLord: 'Jupiter',
          useTamil: true,
        ),
        <String>['குரு', 'சந்', 'சுக்', 'ராகு', 'குரு'],
      );
      expect(
        DashaLabelMapper.mahadashaLabel(
          lord: 'Jupiter',
          useTamil: true,
        ),
        'குரு',
      );
      expect(
        DashaLabelMapper.antardashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          useTamil: true,
        ),
        'குரு/சந்',
      );
      expect(
        DashaLabelMapper.pratyantardashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Rahu',
          useTamil: true,
        ),
        'குரு/சந்/ராகு',
      );
      expect(
        DashaLabelMapper.sookshmadashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Venus',
          sookshmaLord: 'Venus',
          useTamil: true,
        ),
        'குரு/சந்/சுக்/சுக்',
      );
      expect(
        DashaLabelMapper.pranadashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Venus',
          sookshmaLord: 'Rahu',
          pranaLord: 'Jupiter',
          useTamil: true,
        ),
        'குரு/சந்/சுக்/ராகு/குரு',
      );
    });
  });
}
