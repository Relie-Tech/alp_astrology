import 'selected_location_provider.dart';

/// Birth-place defaults for ALP forms.
abstract final class LocationDefaults {
  /// Default India + Tamil Nadu — user picks city; change country/state if needed.
  static SelectedLocationState initial() {
    return forCountryCode('IN');
  }

  /// Maps ISO 3166-1 alpha-2 codes to suggested country/state filters.
  /// Not used for auto-fill; available for future explicit shortcuts.
  static SelectedLocationState forCountryCode(String code) {
    switch (code) {
      case 'IN':
        return const SelectedLocationState(
          country: 'India',
          stateName: 'Tamil Nadu',
        );
      case 'US':
        return const SelectedLocationState(country: 'United States');
      case 'GB':
        return const SelectedLocationState(
          country: 'United Kingdom',
          stateName: 'England',
        );
      case 'AU':
        return const SelectedLocationState(country: 'Australia');
      case 'CA':
        return const SelectedLocationState(country: 'Canada');
      case 'SG':
        return const SelectedLocationState(country: 'Singapore');
      case 'MY':
        return const SelectedLocationState(country: 'Malaysia');
      case 'AE':
        return const SelectedLocationState(
          country: 'United Arab Emirates',
        );
      case 'LK':
        return const SelectedLocationState(country: 'Sri Lanka');
      default:
        final country = _isoCountryNames[code];
        if (country != null) {
          return SelectedLocationState(country: country);
        }
        return const SelectedLocationState(
          country: 'India',
          stateName: 'Tamil Nadu',
        );
    }
  }

  static const Map<String, String> _isoCountryNames = {
    'DE': 'Germany',
    'FR': 'France',
    'IT': 'Italy',
    'ES': 'Spain',
    'NL': 'Netherlands',
    'NZ': 'New Zealand',
    'ZA': 'South Africa',
    'JP': 'Japan',
    'KR': 'South Korea',
    'CN': 'China',
    'PK': 'Pakistan',
    'BD': 'Bangladesh',
    'NP': 'Nepal',
    'QA': 'Qatar',
    'SA': 'Saudi Arabia',
    'KW': 'Kuwait',
    'OM': 'Oman',
    'BH': 'Bahrain',
  };
}
