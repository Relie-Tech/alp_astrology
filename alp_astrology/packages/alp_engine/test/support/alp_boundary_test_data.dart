import 'package:alp_engine/src/utils/nakshatra_resolver.dart';
import 'package:alp_engine/src/services/alp_velocity_calculator.dart';

/// Birth lagna for Jul-1999 with ALP at 239°26′ inside Jyeshtha (Kettai) pada 4.
double alpReferenceJul1999Kettai4LagnaLongitude() {
  return NakshatraResolver.padaStartLongitude(
        nakshatraIndex: 17,
        pada: 4,
      ) +
      (146 / 60);
}

/// Default Thiruvarur coordinates for Jul-1999 reference tests.
const alpReferenceJul1999Latitude = 10.787;
const alpReferenceJul1999Longitude = 79.1378;
const alpReferenceJul1999TimezoneOffsetHours = 5.5;
