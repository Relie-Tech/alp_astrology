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
        'சந்-2',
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
        <String>['குரு-1', 'சந்-2', 'சுக்-2', 'ராகு-5', 'குரு-1'],
      );
      expect(
        DashaLabelMapper.mahadashaLabel(
          lord: 'Jupiter',
          useTamil: true,
        ),
        'குரு-1',
      );
      expect(
        DashaLabelMapper.antardashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          useTamil: true,
        ),
        'குரு-1/சந்-2',
      );
      expect(
        DashaLabelMapper.pratyantardashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Rahu',
          useTamil: true,
        ),
        'குரு-1/சந்-2/ராகு-5',
      );
      expect(
        DashaLabelMapper.sookshmadashaLabel(
          mahadashaLord: 'Jupiter',
          antardashaLord: 'Moon',
          pratyantardashaLord: 'Venus',
          sookshmaLord: 'Venus',
          useTamil: true,
        ),
        'குரு-1/சந்-2/சுக்-2/சுக்-2',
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
        'குரு-1/சந்-2/சுக்-2/ராகு-5/குரு-1',
      );
    });
  });
}
