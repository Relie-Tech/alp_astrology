import 'package:alp_engine/alp_engine.dart';

import '../../../horoscope/presentation/mappers/astrology_display_mapper.dart';

/// Tamil / English labels for Panchangam tab rows.
abstract final class PanchangamDisplayMapper {
  static const Map<String, String> _tamilWeekdays = <String, String>{
    'Monday': 'திங்கள்',
    'Tuesday': 'செவ்வாய்',
    'Wednesday': 'புதன்',
    'Thursday': 'வியாழன்',
    'Friday': 'வெள்ளி',
    'Saturday': 'சனி',
    'Sunday': 'ஞாயிறு',
  };

  static const Map<String, String> _tamilTithis = <String, String>{
    'Pratipada': 'பிரதமை',
    'Dwitiya': 'துவிதியை',
    'Tritiya': 'திருதியை',
    'Chaturthi': 'சதுர்த்தி',
    'Panchami': 'பஞ்சமி',
    'Shashthi': 'சஷ்டி',
    'Saptami': 'சப்தமி',
    'Ashtami': 'அஷ்டமி',
    'Navami': 'நவமி',
    'Dashami': 'தசமி',
    'Ekadashi': 'ஏகாதசி',
    'Dwadashi': 'துவாதசி',
    'Trayodashi': 'திரயோதசி',
    'Chaturdashi': 'சதுர்தசி',
    'Purnima': 'பூர்ணிமை',
  };

  static const Map<String, String> _tamilYogas = <String, String>{
    'Vishkambha': 'விஷ்கம்பம்',
    'Priti': 'பிரீதி',
    'Ayushman': 'ஆயுஷ்மான்',
    'Saubhagya': 'சௌபாக்யம்',
    'Shobhana': 'சோபனம்',
    'Atiganda': 'அதிகண்டம்',
    'Sukarma': 'சுகர்மா',
    'Dhriti': 'த்ருதி',
    'Shula': 'சூலம்',
    'Ganda': 'கண்டம்',
    'Vriddhi': 'விருத்தி',
    'Dhruva': 'த்ருவம்',
    'Vyaghata': 'வியாகாதம்',
    'Harshana': 'ஹர்ஷணம்',
    'Vajra': 'வஜ்ரம்',
    'Siddhi': 'சித்தி',
    'Vyatipata': 'வ்யதீபாதம்',
    'Variyan': 'வரீயான்',
    'Parigha': 'பரிகம்',
    'Shiva': 'சிவம்',
    'Sadhya': 'சாத்யம்',
    'Shubha': 'சுபம்',
    'Shukla': 'சுக்லம்',
    'Brahma': 'பிரம்மா',
    'Indra': 'இந்திரன்',
    'Vaidhriti': 'வைத்ருதி',
  };

  static const Map<String, String> _tamilKaranas = <String, String>{
    'Bava': 'பவம்',
    'Balava': 'பாலவம்',
    'Kaulava': 'கௌலவம்',
    'Taitila': 'தைதிலம்',
    'Garaja': 'கரஜம்',
    'Vanija': 'வணிசை',
    'Vishti': 'விஷ்டி',
    'Shakuni': 'சகுனி',
    'Chatushpada': 'சதுஷ்பாதம்',
    'Naga': 'நாகம்',
    'Kimstughna': 'கிம்ஸ்துக்னம்',
  };

  static const Map<String, String> _tamilMonths = <String, String>{
    'Chithirai': 'சித்திரை',
    'Vaikasi': 'வைகாசி',
    'Aani': 'ஆனி',
    'Aadi': 'ஆடி',
    'Aavani': 'ஆவணி',
    'Purattasi': 'புரட்டாசி',
    'Aippasi': 'ஐப்பசி',
    'Karthigai': 'கார்த்திகை',
    'Margazhi': 'மார்கழி',
    'Thai': 'தை',
    'Masi': 'மாசி',
    'Panguni': 'பங்குனி',
  };

  static const Map<String, String> _tamilYears = <String, String>{
    'Prabhava': 'பிரபவ',
    'Vibhava': 'விபவ',
    'Shukla': 'சுப்ல',
    'Pramoduta': 'பிரமோதூத',
    'Prajapati': 'பிரஜாபதி',
    'Angirasa': 'அங்கீரச',
    'Shrimukha': 'ஸ்ரீமுக',
    'Bhava': 'பவ',
    'Yuva': 'யுவ',
    'Dhatri': 'தாத்ரி',
    'Ishvara': 'ஈஸ்வர',
    'Bahudhanya': 'பஹுதான்ய',
    'Pramadi': 'பிரமாதி',
    'Vikrama': 'விக்ரம',
    'Vrisha': 'விருஷ',
    'Chitrabhanu': 'சித்ரபானு',
    'Svabhanu': 'ஸ்வபானு',
    'Tarana': 'தாரண',
    'Parthiva': 'பார்த்திவ',
    'Vyaya': 'வ்யய',
    'Sarvajit': 'சர்வஜித்',
    'Sarvadhari': 'சர்வதாரி',
    'Virodhi': 'விரோதி',
    'Vikrita': 'விக்ருதி',
    'Khara': 'கர',
    'Nandana': 'நந்தன',
    'Vijaya': 'விஜய',
    'Jaya': 'ஜய',
    'Manmatha': 'மன்மத',
    'Durmukhi': 'துர்முகி',
    'Hevilambi': 'ஹேவிலம்பி',
    'Vilambi': 'விலம்பி',
    'Vikari': 'விகாரி',
    'Sharvari': 'சர்வரி',
    'Plava': 'ப்ளவ',
    'Shubhakrut': 'சுபக்ருது',
    'Shobhakrut': 'சோபக்ருது',
    'Krodhi': 'க்ரோதி',
    'Visvavasu': 'விஸ்வாவசு',
    'Parabhava': 'பராபவ',
    'Plavanga': 'ப்ளவங்க',
    'Kilaka': 'கீலக',
    'Saumya': 'சௌம்ய',
    'Sadharana': 'சாதாரண',
    'Virodhikrut': 'விரோதிக்ருது',
    'Paridhavi': 'பரிதாபி',
    'Pramadicha': 'பிரமாதீச',
    'Ananda': 'ஆனந்த',
    'Rakshasa': 'ராக்ஷஸ',
    'Nala': 'நல',
    'Pingala': 'பிங்கல',
    'Kalayukti': 'கலாயுக்தி',
    'Siddharthi': 'சித்தார்த்தி',
    'Raudra': 'ரௌத்ர',
    'Durmati': 'துர்மதி',
    'Dundubhi': 'துந்துபி',
    'Rudhirodgari': 'ருத்ரோத்காரி',
    'Raktakshi': 'ரக்தாக்ஷி',
    'Krodhana': 'க்ரோதன',
    'Akshaya': 'அக்ஷய',
  };

  static const Map<String, String> _tamilRitus = <String, String>{
    'Shishira': 'சிசிர ருது',
    'Vasanta': 'வசந்த ருது',
    'Grishma': 'கிரிஷ்ம ருது',
    'Varsha': 'வர்ஷ ருது',
    'Sharad': 'சரத் ருது',
    'Hemanta': 'ஹேமந்த ருது',
  };

  static const Map<String, String> _tamilBirds = <String, String>{
    'vulture': 'வல்லூறு',
    'owl': 'ஆந்தை',
    'crow': 'காகம்',
    'cock': 'கோழி',
    'peacock': 'மயில்',
  };

  static const Map<String, String> _tamilActivities = <String, String>{
    'rule': 'அரசு',
    'eat': 'உண்',
    'walk': 'நடை',
    'sleep': 'துயில்',
    'die': 'சாவு',
  };

  static const Map<String, String> _englishActivities = <String, String>{
    'rule': 'Rule',
    'eat': 'Eat',
    'walk': 'Walk',
    'sleep': 'Sleep',
    'die': 'Death',
  };

  static const Map<String, String> _englishBirds = <String, String>{
    'vulture': 'Vulture',
    'owl': 'Owl',
    'crow': 'Crow',
    'cock': 'Cock',
    'peacock': 'Peacock',
  };

  static const Map<String, String> _nakshatraSyllables = <String, String>{
    'Ashwini': 'சு, சே, சோ, லா',
    'Bharani': 'லி, லு, லே, லோ',
    'Krittika': 'அ, ஈ, உ, ஏ',
    'Rohini': 'ஓ, வா, வி, வு',
    'Mrigashira': 'வே, வோ, கா, கி',
    'Ardra': 'கு, கா, ங, ச',
    'Punarvasu': 'கே, கோ, ஹா, ஹி',
    'Pushya': 'ஹு, ஹே, ஹோ',
    'Ashlesha': 'டி, டு, டே, டோ',
    'Magha': 'மா, மி, மு, மே',
    'Purva Phalguni': 'மோ, டா, டி, டு',
    'Uttara Phalguni': 'டே, டோ, பா, பி',
    'Hasta': 'பு, ஷ, ண, ட',
    'Chitra': 'பே, போ, ரா, ரி',
    'Swati': 'ரு, ரே, ரோ, தா',
    'Vishakha': 'தி, து, தே, தோ',
    'Anuradha': 'நா, நி, நு, நே',
    'Jyeshtha': 'நோ, யா, யி, யு',
    'Mula': 'யே, யோ, பா, பி',
    'Purva Ashadha': 'பு, ஷ, ட, ண',
    'Uttara Ashadha': 'பே, போ, ஜா, ஜி',
    'Shravana': 'கி, கு, கே, கோ',
    'Dhanishta': 'கா, கி, கு, கா',
    'Shatabhisha': 'கோ, ஜா, ஜி, ஜு',
    'Purva Bhadrapada': 'சே, சோ, லா, லி',
    'Uttara Bhadrapada': 'லு, லே, லோ, ஆ',
    'Revati': 'தே, தோ, சா, சி',
  };

  static String weekday(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilWeekdays[english] ?? english;
  }

  static String tithiLabel(String english, {required bool isEnglish}) {
    if (english.startsWith('Shukla ') || english.startsWith('Krishna ')) {
      final parts = english.split(' ');
      final paksha = parts.first;
      final name = parts.sublist(1).join(' ');
      if (isEnglish) {
        return english;
      }
      final tamilPaksha = paksha == 'Shukla' ? 'சுக்ல' : 'கிருஷ்ண';
      final tamilName = _tamilTithis[name] ?? name;
      return '$tamilPaksha $tamilName';
    }
    if (isEnglish) {
      return english;
    }
    return _tamilTithis[english] ?? english;
  }

  static String yoga(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilYogas[english] ?? english;
  }

  static String karana(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilKaranas[english] ?? english;
  }

  static String tamilMonth(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilMonths[english] ?? english;
  }

  /// Tamil solar month with day, e.g. "Aani 5" / "ஆனி 5".
  static String tamilMonthWithDay({
    required String englishMonth,
    required String? dayText,
    required bool isEnglish,
  }) {
    final month = tamilMonth(englishMonth, isEnglish: isEnglish);
    if (dayText == null || dayText.isEmpty) {
      return month;
    }
    return isEnglish ? '$englishMonth $dayText' : '$month $dayText';
  }

  static String tamilYear(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return english;
    }
    return _tamilYears[english] ?? english;
  }

  static String solarMonth(String english, {required bool isEnglish}) {
    return AstrologyDisplayMapper.sign(english, isEnglish: isEnglish);
  }

  static String ritu(String english, {required bool isEnglish}) {
    if (isEnglish) {
      return '$english Ritu';
    }
    return _tamilRitus[english] ?? english;
  }

  static String planetLord(String english, {required bool isEnglish}) {
    return AstrologyDisplayMapper.planet(english, isEnglish: isEnglish);
  }

  static String bird(String english, {required bool isEnglish}) {
    final key = english.toLowerCase();
    if (isEnglish) {
      return _englishBirds[key] ?? english;
    }
    return _tamilBirds[key] ?? english;
  }

  static String activity(String english, {required bool isEnglish}) {
    final key = english.toLowerCase();
    if (isEnglish) {
      return _englishActivities[key] ?? english;
    }
    return _tamilActivities[key] ?? english;
  }

  static String nakshatraSyllables(
    String nakshatraEnglish, {
    required bool isEnglish,
  }) {
    if (isEnglish) {
      return _latinSyllables[nakshatraEnglish] ?? '—';
    }
    return _nakshatraSyllables[nakshatraEnglish] ?? '—';
  }

  static const Map<String, String> _latinSyllables = <String, String>{
    'Pushya': 'Hu, He, Ho',
    'Ashwini': 'Chu, Che, Cho, La',
    'Bharani': 'Li, Lu, Le, Lo',
  };

  static String formatAyanamsa(double degrees) {
    final wholeDegrees = degrees.floor();
    final minutesTotal = (degrees - wholeDegrees) * 60;
    final minutes = minutesTotal.floor();
    final seconds = ((minutesTotal - minutes) * 60).round();
    return "$wholeDegrees° ${minutes.toString().padLeft(2, '0')}' "
        "${seconds.toString().padLeft(2, '0')}\"";
  }

  static String formatTimeRange(PanchangamTimeRange range) {
    return '${_formatHms(range.start)} – ${_formatHms(range.end)}';
  }

  static String _formatHms(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  static String formatSunTime(DateTime value) => _formatHms(value);

  /// ALP-style timestamp for panchanga transition rows.
  static String formatPanchangaInstant(DateTime value) {
    const months = <String>[
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final day = value.day.toString().padLeft(2, '0');
    final month = months[value.month - 1];
    final year = value.year;
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    final second = value.second.toString().padLeft(2, '0');
    return '$day-$month-$year $hour:$minute:$second';
  }

  /// Start / end lines for nakshatra, tithi, etc.
  static String? formatPanchangaPeriod({
    required DateTime? start,
    required DateTime? end,
    required bool isEnglish,
  }) {
    if (start == null && end == null) {
      return null;
    }

    final lines = <String>[];
    if (start != null) {
      lines.add(
        isEnglish
            ? 'Starts ${formatPanchangaInstant(start)}'
            : 'தொடக்கம் ${formatPanchangaInstant(start)}',
      );
    }
    if (end != null) {
      lines.add(
        isEnglish
            ? 'Ends ${formatPanchangaInstant(end)}'
            : 'முடிவு ${formatPanchangaInstant(end)}',
      );
    }
    return lines.join('\n');
  }
}
