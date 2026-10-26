import 'package:alp_engine/alp_engine.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/mappers/alp_boundary_display_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpBoundaryDisplayMapper', () {
    test('formats ALP period panel labels in English', () {
      const birthLagna = 239.43333333333334;
      const engine = AlpLinearBoundaryTimeEngine();
      final birth = DateTime(1999, 7, 16, 16, 24, 0);
      final event = DateTime(2026, 4, 19, 11, 42, 24);

      final window = engine.calculateBoundariesSync(
        birthLagnaLongitude: birthLagna,
        birthDateTime: birth,
        eventLocalDateTime: event,
      );

      final model = AlpBoundaryDisplayMapper.fromTimeWindow(
        window: window,
        birthLagnaLongitude: birthLagna,
        isEnglish: true,
      );

      expect(model.alpRashiNavLabel, isNotEmpty);
      expect(model.alpPulliNavLabel, contains('Shatabhisha'));
      expect(model.padaSectionTitle, contains('Pada'));
      expect(model.padaSectionTitle, isNot(contains('ALP Lagna')));
      expect(model.rashiSectionTitle, contains('Sign'));
      expect(model.rashiSectionTitle, isNot(contains('ALP Lagna')));
      expect(model.padaRangeLabel, contains(' to '));
      expect(model.rashiRangeLabel, contains(' to '));
      expect(model.padaRangeLabel, isNot(contains('16:24:00 to 16:24:00')));
    });
  });
}
