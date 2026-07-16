import 'package:alp_mobile_app/features/location/domain/location_search_utils.dart';
import 'package:alp_mobile_app/features/location/presentation/providers/location_defaults.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initial defaults to India and Tamil Nadu', () {
    final defaults = LocationDefaults.initial();
    expect(defaults.country, 'India');
    expect(defaults.stateName, 'Tamil Nadu');
    expect(defaults.cityQuery, isEmpty);
    expect(defaults.selected, isNull);
  });

  test('Puducherry displays as Pondicherry', () {
    expect(LocationSearchUtils.displayStateName('Puducherry'), 'Pondicherry');
    expect(LocationSearchUtils.canonicalStateName('Pondicherry'), 'Puducherry');
  });

  test('India device defaults to Tamil Nadu', () {
    final defaults = LocationDefaults.forCountryCode('IN');
    expect(defaults.country, 'India');
    expect(defaults.stateName, 'Tamil Nadu');
  });

  test('US device defaults to United States without state', () {
    final defaults = LocationDefaults.forCountryCode('US');
    expect(defaults.country, 'United States');
    expect(defaults.stateName, isNull);
  });

  test('UK device defaults to United Kingdom and England', () {
    final defaults = LocationDefaults.forCountryCode('GB');
    expect(defaults.country, 'United Kingdom');
    expect(defaults.stateName, 'England');
  });

  test('unknown device falls back to India', () {
    final defaults = LocationDefaults.forCountryCode('ZZ');
    expect(defaults.country, 'India');
    expect(defaults.stateName, 'Tamil Nadu');
  });
}
