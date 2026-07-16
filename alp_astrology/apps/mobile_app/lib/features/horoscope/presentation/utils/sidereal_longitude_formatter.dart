/// Formats sidereal longitude as `00s 26° 41' 37"` (0-based sign index).
abstract final class SiderealLongitudeFormatter {
  static String format(double longitude) {
    final normalized = ((longitude % 360) + 360) % 360;
    final signIndex = (normalized / 30).floor() % 12;
    final inSign = normalized - (signIndex * 30);
    final degrees = inSign.floor();
    final minuteTotal = (inSign - degrees) * 60;
    final minutes = minuteTotal.floor();
    final seconds = (((minuteTotal - minutes) * 60).floor()).clamp(0, 59);

    return '${signIndex.toString().padLeft(2, '0')}s '
        '${degrees.toString().padLeft(2, '0')}° '
        '${minutes.toString().padLeft(2, '0')}\' '
        '${seconds.toString().padLeft(2, '0')}"';
  }
}
