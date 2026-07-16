import 'panchanga_constants.dart';

/// Resolves sidereal nakshatra / pada boundaries from longitude.
abstract final class NakshatraResolver {
  static const double spanDegrees = 360 / 27;
  static const double padaSpanDegrees = spanDegrees / 4;

  /// Resolves nakshatra and pada for a sidereal longitude.
  static ({String name, int index, int pada}) resolve(double longitude) {
    final normalized = _normalize(longitude);
    final index = (normalized / spanDegrees).floor() %
        PanchangaConstants.nakshatraNames.length;
    final offsetInNakshatra = normalized - (index * spanDegrees);
    final pada =
        (offsetInNakshatra / padaSpanDegrees).floor().clamp(0, 3) + 1;

    return (
      name: PanchangaConstants.nakshatraNames[index],
      index: index,
      pada: pada,
    );
  }

  /// Longitude where [pada] (1–4) of [nakshatraIndex] begins.
  static double padaStartLongitude({
    required int nakshatraIndex,
    required int pada,
  }) {
    return _normalize(
      (nakshatraIndex * spanDegrees) + ((pada - 1) * padaSpanDegrees),
    );
  }

  /// Longitude where [pada] (1–4) of [nakshatraIndex] ends.
  static double padaEndLongitude({
    required int nakshatraIndex,
    required int pada,
  }) {
    return _normalize(
      (nakshatraIndex * spanDegrees) + (pada * padaSpanDegrees),
    );
  }

  static double _normalize(double degrees) {
    var normalized = degrees % 360;
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized;
  }
}
