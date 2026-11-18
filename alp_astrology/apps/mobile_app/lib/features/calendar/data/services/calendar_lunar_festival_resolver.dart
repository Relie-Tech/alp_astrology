import 'package:alp_engine/alp_engine.dart';

import '../../../panchangam/presentation/models/panchangam_month_models.dart';
import '../../domain/entities/calendar_event.dart';

/// Panchangam-derived lunar festivals (offline engine, not vrata days).
abstract final class CalendarLunarFestivalResolver {
  static List<CalendarEvent> resolve(PanchangamMonthData month) {
    final events = <CalendarEvent>[];
    final seen = <String>{};

    void add(
      DateTime date,
      String id,
      String titleEn,
      String titleTa, {
      String descriptionEn = 'Tamil lunar festival',
      String descriptionTa = 'தமிழ் சந்திர பண்டிகை',
    }) {
      final key = '${date.year}-${date.month}-${date.day}|$id';
      if (seen.contains(key)) {
        return;
      }
      seen.add(key);
      events.add(
        CalendarEvent(
          id: '${id}_${date.year}${date.month}${date.day}',
          date: date,
          titleEnglish: titleEn,
          titleTamil: titleTa,
          descriptionEnglish: descriptionEn,
          descriptionTamil: descriptionTa,
          type: CalendarEventType.festival,
        ),
      );
    }

    for (var index = 0; index < month.days.length; index++) {
      final cell = month.days[index];
      final result = cell.result;
      final tamilMonth = result.tamilMonth.primary;
      final tamilDay = int.tryParse(result.tamilMonth.secondary ?? '');
      final tithi = result.tithi.primary;
      final nakshatra = result.nakshatra.primary;
      final isPournami = tithi == 'Shukla Purnima' || tithi == 'Purnima';
      final isAmavasai = tithi == 'Krishna Purnima' || tithi == 'Amavasya';

      if (tamilMonth == 'Chithirai' && isPournami) {
        add(cell.date, 'chitra_pournami', 'Chitra Pournami', 'சித்ரா பௌர்ணமி');
      }
      if (tamilMonth == 'Vaikasi' && nakshatra == 'Vishakha') {
        add(cell.date, 'vaikasi_visakam', 'Vaikasi Visakam', 'வைகாசி விசாகம்');
      }
      if (tamilMonth == 'Vaikasi' && isPournami) {
        add(
          cell.date,
          'pournami_girivalam',
          'Pournami Girivalam',
          'பௌர்ணமி கிரிவலம்',
        );
      }
      if (tamilMonth == 'Karthigai' && isPournami) {
        add(cell.date, 'karthigai_deepam', 'Karthigai Deepam', 'கார்த்திகை தீபம்');
      }
      if (tamilMonth == 'Aadi' && tamilDay == 18) {
        add(cell.date, 'aadi_perukku', 'Aadi Perukku', 'ஆடிப்பெருக்கு');
      }
      if (tamilMonth == 'Aadi' && isAmavasai) {
        add(cell.date, 'aadi_amavasai', 'Aadi Amavasai', 'ஆடி அமாவாசை');
      }
      if (tamilMonth == 'Thai' && isAmavasai) {
        add(cell.date, 'thai_amavasai', 'Thai Amavasai', 'தை அமாவாசை');
      }
      if (tamilMonth == 'Purattasi' && isAmavasai) {
        add(
          cell.date,
          'mahalaya_amavasai',
          'Mahalaya Amavasai',
          'மகாளய அமாவாசை',
        );
      }
      if (tamilMonth == 'Aippasi' && isAmavasai) {
        add(cell.date, 'deepavali', 'Deepavali', 'தீபாவளி');
      }
      if (tamilMonth == 'Panguni' && isPournami) {
        add(cell.date, 'panguni_uthiram', 'Panguni Uthiram', 'பங்குனி உத்திரம்');
      }
      if (tamilMonth == 'Margazhi' && isPournami) {
        add(cell.date, 'arudra_darshan', 'Arudra Darshan', 'திருவாதிரை');
      }

      final sunNakshatra = _approxSunNakshatra(result);
      final prevSunNakshatra = index > 0
          ? _approxSunNakshatra(month.days[index - 1].result)
          : null;

      if (sunNakshatra == 'Krittika' && prevSunNakshatra == 'Bharani') {
        add(
          cell.date,
          'agni_nakshatram_start',
          'Start of Agni Nakshatram',
          'அக்னி நட்சத்திரம் தொடக்கம்',
        );
      }
      if (sunNakshatra == 'Anuradha' && prevSunNakshatra == 'Vishakha') {
        add(
          cell.date,
          'agni_nakshatram_end',
          'End of Agni Nakshatram',
          'அக்னி நட்சத்திரம் முடிவு',
        );
      }
    }

    events.sort((a, b) => a.date.compareTo(b.date));
    return events;
  }

  static String _approxSunNakshatra(PanchangamDayResult result) {
    const monthNames = [
      'Chithirai',
      'Vaikasi',
      'Aani',
      'Aadi',
      'Aavani',
      'Purattasi',
      'Aippasi',
      'Karthigai',
      'Margazhi',
      'Thai',
      'Masi',
      'Panguni',
    ];
    const nakshatraNames = [
      'Ashwini',
      'Bharani',
      'Krittika',
      'Rohini',
      'Mrigashira',
      'Ardra',
      'Punarvasu',
      'Pushya',
      'Ashlesha',
      'Magha',
      'Purva Phalguni',
      'Uttara Phalguni',
      'Hasta',
      'Chitra',
      'Swati',
      'Vishakha',
      'Anuradha',
      'Jyeshtha',
      'Mula',
      'Purva Ashadha',
      'Uttara Ashadha',
      'Shravana',
      'Dhanishta',
      'Shatabhisha',
      'Purva Bhadrapada',
      'Uttara Bhadrapada',
      'Revati',
    ];

    final monthIdx = monthNames.indexOf(result.tamilMonth.primary);
    if (monthIdx < 0) {
      return '';
    }
    final day = int.tryParse(result.tamilMonth.secondary ?? '') ?? 1;
    final clampedDay = day.clamp(1, 30);
    final sunLongitude =
        monthIdx * 30.0 + ((clampedDay - 1) / 30.0) * 30.0;
    final index = (sunLongitude / (360.0 / nakshatraNames.length)).floor() %
        nakshatraNames.length;
    return nakshatraNames[index];
  }
}
