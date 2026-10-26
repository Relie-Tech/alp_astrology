/// Formats sidereal longitude as `00s 26° 41' 37"` (0-based sign index).
abstract final class SiderealLongitudeFormatter {
  static String format(double longitude) {
    final normalized = ((longitude % 360) + 360) % 360;
    final signIndex = (normalized / 30).floor() % 12;
    final inSign = normalized - (signIndex * 30);
    var degrees = inSign.floor();
    final minuteTotal = (inSign - degrees) * 60;
    var minutes = minuteTotal.floor();
    var seconds = ((minuteTotal - minutes) * 60).round();
    if (seconds >= 60) {
      seconds -= 60;
      minutes += 1;
    }
    if (minutes >= 60) {
      minutes -= 60;
      degrees += 1;
    }

    return '${signIndex.toString().padLeft(2, '0')}s '
        '${degrees.toString().padLeft(2, '0')}° '
        '${minutes.toString().padLeft(2, '0')}\' '
        '${seconds.toString().padLeft(2, '0')}"';
  }
}
