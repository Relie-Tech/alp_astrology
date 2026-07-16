import 'package:alp_mobile_app/features/settings/domain/ayanamsa_preference_mapper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweph/sweph.dart';

void main() {
  group('AyanamsaPreferenceMapper', () {
    test('maps lahiri to SE_SIDM_LAHIRI', () {
      expect(
        AyanamsaPreferenceMapper.toSiderealMode('lahiri'),
        SiderealMode.SE_SIDM_LAHIRI,
      );
      expect(AyanamsaPreferenceMapper.toSiderealMode('lahiri').value, 1);
    });

    test('maps raman to SE_SIDM_RAMAN', () {
      expect(
        AyanamsaPreferenceMapper.toSiderealMode('raman'),
        SiderealMode.SE_SIDM_RAMAN,
      );
    });

    test('falls back to Lahiri for unknown ids', () {
      expect(
        AyanamsaPreferenceMapper.toSiderealMode('unknown'),
        SiderealMode.SE_SIDM_LAHIRI,
      );
    });
  });
}
