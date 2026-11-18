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
    'Purnima': 'பௌர்ணமி',
    'Amavasya': 'அமாவாசை',
  };

  static const Map<String, String> _tamilYogas = <String, String>{
    'Vishkambha': 'விஷ்கம்பம்',
    'Priti': 'பிரீதி',
    'Ayushman': 'ஆயுஷ்மான்',
    'Saubhagya': 'சௌபாக்யம்',
    'Shobhana': 'சோபனம்',
    'Atiganda': 'அதிகண்டம்',
    'Sukarma': 'சுகர்மா',
    'Dhriti': 'திருதி',
    'Shula': 'சூலம்',
    'Ganda': 'கண்டம்',
    'Vriddhi': 'விருத்தி',
    'Dhruva': 'துருவம்',
    'Vyaghata': 'வியாகாதம்',
    'Harshana': 'ஹர்ஷணம்',
    'Vajra': 'வஜ்ரம்',
    'Siddhi': 'சித்தி',
    'Vyatipata': 'வியதீபாதம்',
    'Variyan': 'வரீயான்',
    'Parigha': 'பரிகம்',
    'Shiva': 'சிவம்',
    'Siddha': 'சித்தம்',
    'Sadhya': 'சாத்யம்',
    'Shubha': 'சுபம்',
    'Shukla': 'சுக்லம்',
    'Brahma': 'பிரம்மா',
    'Indra': 'இந்திரன்',
    'Vaidhriti': 'வைதிருதி',
  };

  static const Map<String, String> _tamilKaranas = <String, String>{
    'Bava': 'பவம்',
    'Balava': 'பாலவம்',
    'Kaulava': 'கௌலவம்',
    'Taitila': 'தைதுலை',
    'Garaja': 'கரசை',
    'Vanija': 'வணிசை',
    'Vishti': 'பத்திரை',
    'Shakuni': 'சகுனி',
    'Chatushpada': 'சதுஷ்பாதம்',
    'Naga': 'நாகவம்',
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
    'Shukla': 'சுக்ல',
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
    'Sarvajit': 'சர்வজিৎ',
    'Sarvadhari': 'சர்வதாரி',
    'Virodhi': 'விரோதி',
    'Vikrita': 'விக்ருதி',
    'Khara': 'கர',
    'Nandana': 'நந்தன',
    'Vijaya': 'விஜய',
    'Jaya': 'ஜய',
    'Manmatha': 'மன்மத',
    'Durmukhi': 'துர்முகி',
    'Hevilambi': 'ஹேவிளம்பி',
    'Vilambi': 'விளம்பி',
    'Vikari': 'விகாரி',
    'Sharvari': 'சார்வரி',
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
    'Nala': 'நள',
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
    'Grishma': 'கிரீஷ்ம ருது',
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
    'Pushya': 'ஹு, ஹே, ஹோ, ட',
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
    if (english == 'Amavasya' ||
        english == 'Krishna Amavasya' ||
        english == 'Krishna Purnima') {
      return isEnglish ? 'Amavasya' : 'அமாவாசை';
    }
    if (english == 'Purnima' || english == 'Shukla Purnima') {
      return isEnglish ? 'Purnima' : 'பௌர்ணமி';
    }
    if (english.startsWith('Shukla ') || english.startsWith('Krishna ')) {
      final parts = english.split(' ');
      final paksha = parts.first;
      final name = parts.sublist(1).join(' ');
      if (name == 'Purnima' && paksha == 'Krishna') {
        return isEnglish ? 'Amavasya' : 'அமாவாசை';
      }
      if (name == 'Purnima' && paksha == 'Shukla') {
        return isEnglish ? 'Purnima' : 'பௌர்ணமி';
      }
      if (name == 'Amavasya') {
        return isEnglish ? 'Amavasya' : 'அமாவாசை';
      }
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
    'Ashwini': 'Chu, Che, Cho, La',
    'Bharani': 'Li, Lu, Le, Lo',
    'Krittika': 'A, Ee, U, E',
    'Rohini': 'O, Va, Vi, Vu',
    'Mrigashira': 'Ve, Vo, Ka, Ki',
    'Ardra': 'Ku, Gha, Nga, Chha',
    'Punarvasu': 'Ke, Ko, Ha, Hi',
    'Pushya': 'Hu, He, Ho, Da',
    'Ashlesha': 'Di, Du, De, Do',
    'Magha': 'Ma, Mi, Mu, Me',
    'Purva Phalguni': 'Mo, Ta, Ti, Tu',
    'Uttara Phalguni': 'Te, To, Pa, Pi',
    'Hasta': 'Pu, Sha, Na, Tha',
    'Chitra': 'Pe, Po, Ra, Ri',
    'Swati': 'Ru, Re, Ro, Ta',
    'Vishakha': 'Ti, Tu, Te, To',
    'Anuradha': 'Na, Ni, Nu, Ne',
    'Jyeshtha': 'No, Ya, Yi, Yu',
    'Mula': 'Ye, Yo, Bha, Bhi',
    'Purva Ashadha': 'Bhu, Dha, Pha, Dhad',
    'Uttara Ashadha': 'Bhe, Bho, Ja, Ji',
    'Shravana': 'Ju, Je, Jo, Gha',
    'Dhanishta': 'Ga, Gi, Gu, Ge',
    'Shatabhisha': 'Go, Sa, Si, Su',
    'Purva Bhadrapada': 'Se, So, Da, Di',
    'Uttara Bhadrapada': 'Du, Tha, Jna, Dha',
    'Revati': 'De, Do, Cha, Chi',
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

  static const Map<String, String> _nakshatraDevatas = <String, String>{
    'Ashwini': 'அஸ்வினி குமாரர்கள்',
    'Bharani': 'யமன்',
    'Krittika': 'அக்னி',
    'Rohini': 'பிரம்மா',
    'Mrigashira': 'சந்திரன்',
    'Ardra': 'ருத்ரன்',
    'Punarvasu': 'அதிதி',
    'Pushya': 'பிரஹஸ்பதி',
    'Ashlesha': 'சர்ப்பம்',
    'Magha': 'பித்ருக்கள்',
    'Purva Phalguni': 'பகம்',
    'Uttara Phalguni': 'அரியமான்',
    'Hasta': 'சூரியன் / சாவித்ரி',
    'Chitra': 'விஸ்வகர்மா',
    'Swati': 'வாயு',
    'Vishakha': 'இந்திராக்னி',
    'Anuradha': 'மித்ரன்',
    'Jyeshtha': 'இந்திரன்',
    'Mula': 'நிருதி',
    'Purva Ashadha': 'அபஸ் / வருணன்',
    'Uttara Ashadha': 'விஸ்வேதேவர்',
    'Shravana': 'மஹாவிஷ்ணு',
    'Dhanishta': 'அஷ்ட வசுக்கள்',
    'Shatabhisha': 'வருணன்',
    'Purva Bhadrapada': 'அஜைகபாதர்',
    'Uttara Bhadrapada': 'அகிர்புத்னியர்',
    'Revati': 'பூஷா',
  };

  static const Map<String, String> _nakshatraDevatasEn = <String, String>{
    'Ashwini': 'Ashwini Kumaras',
    'Bharani': 'Yama',
    'Krittika': 'Agni',
    'Rohini': 'Brahma',
    'Mrigashira': 'Chandra / Soma',
    'Ardra': 'Rudra',
    'Punarvasu': 'Aditi',
    'Pushya': 'Brihaspati',
    'Ashlesha': 'Sarpa / Naga',
    'Magha': 'Pitrus',
    'Purva Phalguni': 'Bhaga',
    'Uttara Phalguni': 'Aryaman',
    'Hasta': 'Savita / Surya',
    'Chitra': 'Vishwakarma',
    'Swati': 'Vayu',
    'Vishakha': 'Indragni',
    'Anuradha': 'Mitra',
    'Jyeshtha': 'Indra',
    'Mula': 'Nirriti',
    'Purva Ashadha': 'Apas / Varuna',
    'Uttara Ashadha': 'Visvedevas',
    'Shravana': 'Maha Vishnu',
    'Dhanishta': 'Ashta Vasus',
    'Shatabhisha': 'Varuna',
    'Purva Bhadrapada': 'Aja Ekapada',
    'Uttara Bhadrapada': 'Ahirbudhnya',
    'Revati': 'Pushan',
  };

  static String nakshatraDevata(String nakshatra, {required bool isEnglish}) {
    if (isEnglish) {
      return _nakshatraDevatasEn[nakshatra] ?? 'Agni';
    }
    return _nakshatraDevatas[nakshatra] ?? 'அக்னி';
  }

  static const Map<String, String> _tithiDevatas = <String, String>{
    'Pratipada': 'அக்னி',
    'Dwitiya': 'பிரம்மா',
    'Tritiya': 'கௌரி',
    'Chaturthi': 'விநாயகர்',
    'Panchami': 'நாகர் / சர்ப்பம்',
    'Shashthi': 'முருகன்',
    'Saptami': 'சூரியன்',
    'Ashtami': 'சிவபெருமான்',
    'Navami': 'துர்க்கை',
    'Dashami': 'எமன்',
    'Ekadashi': 'மஹாவிஷ்ணு',
    'Dwadashi': 'மஹாவிஷ்ணு',
    'Trayodashi': 'மன்மதன்',
    'Chaturdashi': 'சிவன்',
    'Purnima': 'சந்திரன்',
    'Amavasya': 'பித்ருக்கள்',
  };

  static const Map<String, String> _tithiDevatasEn = <String, String>{
    'Pratipada': 'Agni',
    'Dwitiya': 'Brahma',
    'Tritiya': 'Gauri',
    'Chaturthi': 'Ganesha',
    'Panchami': 'Naga / Sarpa',
    'Shashthi': 'Kartikeya',
    'Saptami': 'Surya',
    'Ashtami': 'Shiva',
    'Navami': 'Durga',
    'Dashami': 'Yama',
    'Ekadashi': 'Maha Vishnu',
    'Dwadashi': 'Maha Vishnu',
    'Trayodashi': 'Kamadeva',
    'Chaturdashi': 'Shiva',
    'Purnima': 'Moon',
    'Amavasya': 'Pitrus',
  };

  static String tithiDevata(String tithiRaw, {required bool isEnglish}) {
    final tithiClean = tithiRaw.replaceAll('Shukla ', '').replaceAll('Krishna ', '').trim();
    if (isEnglish) {
      return _tithiDevatasEn[tithiClean] ?? 'Maha Vishnu';
    }
    return _tithiDevatas[tithiClean] ?? 'மஹாவிஷ்ணு';
  }

  static const Map<String, String> _tithiSoonyaRasis = <String, String>{
    'Pratipada': 'துலாம் - மகரம்',
    'Dwitiya': 'தனுசு - மீனம்',
    'Tritiya': 'சிம்மம் - மகரம்',
    'Chaturthi': 'ரிஷபம் - கும்பம்',
    'Panchami': 'மிதுனம் - கன்னி',
    'Shashthi': 'மேஷம் - சிம்மம்',
    'Saptami': 'தனுசு - கடகம்',
    'Ashtami': 'மிதுனம் - கன்னி',
    'Navami': 'சிம்மம் - விருச்சிகம்',
    'Dashami': 'சிம்மம் - விருச்சிகம்',
    'Ekadashi': 'தனுசு - மீனம்',
    'Dwadashi': 'துலாம் - மகரம்',
    'Trayodashi': 'ரிஷபம் - சிம்மம்',
    'Chaturdashi': 'மிதுனம் - கன்னி - தனுசு - மீனம்',
    'Purnima': '—',
    'Amavasya': '—',
  };

  static const Map<String, String> _tithiSoonyaRasisEn = <String, String>{
    'Pratipada': 'Libra - Capricorn',
    'Dwitiya': 'Sagittarius - Pisces',
    'Tritiya': 'Leo - Capricorn',
    'Chaturthi': 'Taurus - Aquarius',
    'Panchami': 'Gemini - Virgo',
    'Shashthi': 'Aries - Leo',
    'Saptami': 'Sagittarius - Cancer',
    'Ashtami': 'Gemini - Virgo',
    'Navami': 'Leo - Scorpio',
    'Dashami': 'Leo - Scorpio',
    'Ekadashi': 'Sagittarius - Pisces',
    'Dwadashi': 'Libra - Capricorn',
    'Trayodashi': 'Taurus - Leo',
    'Chaturdashi': 'Gemini - Virgo - Sagittarius - Pisces',
    'Purnima': '—',
    'Amavasya': '—',
  };

  static String tithiSoonyaRasis(String tithiRaw, {required bool isEnglish}) {
    final tithiClean = tithiRaw.replaceAll('Shukla ', '').replaceAll('Krishna ', '').trim();
    if (isEnglish) {
      return _tithiSoonyaRasisEn[tithiClean] ?? 'Libra - Capricorn';
    }
    return _tithiSoonyaRasis[tithiClean] ?? 'துலாம் - மகரம்';
  }

  static const Map<String, String> _karanaDevatas = <String, String>{
    'Bava': 'இந்திரன்',
    'Balava': 'சாஸ்தா',
    'Kaulava': 'மித்ரன்',
    'Taitila': 'ஆர்யமா',
    'Garaja': 'பூமி',
    'Vanija': 'ஸ்ரீ தேவி',
    'Vishti': 'யமன்',
    'Shakuni': 'கலியுகன்',
    'Chatushpada': 'விருஷபம்',
    'Naga': 'சர்ப்பம்',
    'Kimstughna': 'வாயு',
  };

  static const Map<String, String> _karanaLords = <String, String>{
    'Bava': 'சூரியன்',
    'Balava': 'ராகு',
    'Kaulava': 'செவ்வாய்',
    'Taitila': 'புதன்',
    'Garaja': 'குரு',
    'Vanija': 'சுக்கிரன்',
    'Vishti': 'சனி',
    'Shakuni': 'ராகு',
    'Chatushpada': 'கேது',
    'Naga': 'ராகு',
    'Kimstughna': 'கேது',
  };

  static String karanaDevata(String karana, {required bool isEnglish}) {
    return _karanaDevatas[karana] ?? (isEnglish ? 'Sastha' : 'சாஸ்தா');
  }

  static String karanaLord(String karana, {required bool isEnglish}) {
    final lord = _karanaLords[karana] ?? (isEnglish ? 'Rahu' : 'ராகு');
    return isEnglish ? AstrologyDisplayMapper.planet(lord, isEnglish: true) : lord;
  }
}
