/// Sunrise, sunset, and next-day sunrise for a calendar day at one location.
class RiseSetTimes {
  /// Creates [RiseSetTimes].
  const RiseSetTimes({
    required this.sunrise,
    required this.sunset,
    required this.nextSunrise,
  });

  /// Local sunrise on the selected day.
  final DateTime sunrise;

  /// Local sunset on the selected day.
  final DateTime sunset;

  /// Local sunrise on the following day.
  final DateTime nextSunrise;
}
