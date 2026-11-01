import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/features/panchangam/presentation/mappers/panchangam_display_mapper.dart';

void main() {
  group('PanchangamDisplayMapper Devatas and Associations', () {
    test('returns correct Krittika nakshatra devata', () {
      expect(
        PanchangamDisplayMapper.nakshatraDevata('Krittika', isEnglish: false),
        'அக்னி',
      );
      expect(
        PanchangamDisplayMapper.nakshatraDevata('Krittika', isEnglish: true),
        'Agni',
      );
    });

    test('returns correct Dwadashi tithi devata and soonya rasis', () {
      expect(
        PanchangamDisplayMapper.tithiDevata('Shukla Dwadashi', isEnglish: false),
        'மஹாவிஷ்ணு',
      );
      expect(
        PanchangamDisplayMapper.tithiSoonyaRasis('Shukla Dwadashi', isEnglish: false),
        'துலாம் - மகரம்',
      );
    });

    test('returns correct Balava karana devata and lord', () {
      expect(
        PanchangamDisplayMapper.karanaDevata('Balava', isEnglish: false),
        'சாஸ்தா',
      );
      expect(
        PanchangamDisplayMapper.karanaLord('Balava', isEnglish: false),
        'ராகு',
      );
    });
  });
}

