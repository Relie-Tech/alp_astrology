import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import 'horoscope_dasha_updater.dart';

/// Refreshes event-moment Vimshottari dasha without ephemeris work.
class HoroscopeEventUpdater {
  /// Creates [HoroscopeEventUpdater].
  const HoroscopeEventUpdater({
    HoroscopeDashaUpdater? dashaUpdater,
  }) : _dashaUpdater = dashaUpdater ?? const HoroscopeDashaUpdater();

  final HoroscopeDashaUpdater _dashaUpdater;

  /// Applies [eventMoment] dasha to [base].
  Future<HoroscopeResult> applyEventMoment({
    required HoroscopeResult base,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
  }) {
    return _dashaUpdater.applyEventMoment(
      base: base,
      birthDetails: birthDetails,
      eventMoment: eventMoment,
    );
  }
}
