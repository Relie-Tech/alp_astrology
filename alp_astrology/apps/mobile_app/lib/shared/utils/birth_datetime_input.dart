import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Returns false when [digits] (0–8 chars, no slashes) is not a valid partial DOB.
bool isValidBirthDateDigits(String digits) {
  if (digits.length > 8) {
    return false;
  }
  if (digits.isEmpty) {
    return true;
  }

  if (digits.length >= 2) {
    final day = int.parse(digits.substring(0, 2));
    if (day < 1 || day > 31) {
      return false;
    }
  }

  if (digits.length >= 3) {
    final monthFirstDigit = int.parse(digits[2]);
    if (monthFirstDigit > 1) {
      return false;
    }
  }

  if (digits.length >= 4) {
    final month = int.parse(digits.substring(2, 4));
    if (month < 1 || month > 12) {
      return false;
    }
  }

  if (digits.length >= 5) {
    final yearFirstDigit = int.parse(digits[4]);
    if (yearFirstDigit != 1 && yearFirstDigit != 2) {
      return false;
    }
  }

  if (digits.length >= 6) {
    final yearPrefix = digits.substring(4, 6);
    if (yearPrefix != '19' && yearPrefix != '20') {
      return false;
    }
  }

  if (digits.length == 8) {
    return parseBirthDate(_formatBirthDateDigits(digits)) != null;
  }

  return true;
}

String _formatBirthDateDigits(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i == 2 || i == 4) {
      buffer.write('/');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Auto-formats typed digits into `DD/MM/YYYY` with live range checks.
class DobSlashFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (!isValidBirthDateDigits(digits)) {
      return oldValue;
    }

    final text = _formatBirthDateDigits(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Parses `DD/MM/YYYY` into a [DateTime] (date only).
DateTime? parseBirthDate(String text) {
  final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text.trim());
  if (match == null) {
    return null;
  }

  final day = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  final year = int.tryParse(match.group(3)!);
  if (day == null || month == null || year == null) {
    return null;
  }
  if (month < 1 || month > 12 || day < 1 || day > 31 || year < 1900) {
    return null;
  }

  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }

  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  if (date.isAfter(todayDate)) {
    return null;
  }
  return date;
}

/// User-facing validation message for the DOB field, or `null` when valid.
String? birthDateInputError(
  String text, {
  required bool isEnglish,
  bool requireComplete = true,
}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) {
    return requireComplete
        ? (isEnglish ? 'Enter date of birth' : 'பிறந்த தேதியை உள்ளிடவும்')
        : null;
  }

  final isComplete = RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(trimmed);
  if (!isComplete) {
    return requireComplete
        ? (isEnglish
            ? 'Use DD/MM/YYYY format'
            : 'நாள்/மாதம்/வருடம் வடிவத்தில் உள்ளிடவும்')
        : null;
  }

  if (parseBirthDate(trimmed) == null) {
    return isEnglish ? 'Invalid date' : 'தவறான தேதி';
  }

  return null;
}

/// Builds `DD/MM/YYYY` from segmented field values.
String composeBirthDateText({
  required String dayText,
  required String monthText,
  required String yearText,
}) {
  return '$dayText/$monthText/$yearText';
}

/// Parses segmented day, month, and year fields.
DateTime? parseBirthDateSegments({
  required String dayText,
  required String monthText,
  required String yearText,
}) {
  if (dayText.length != 2 || monthText.length != 2 || yearText.length != 4) {
    return null;
  }
  return parseBirthDate(
    composeBirthDateText(
      dayText: dayText,
      monthText: monthText,
      yearText: yearText,
    ),
  );
}

/// Fills segmented controllers from [date].
void applyBirthDateToControllers(
  DateTime? date, {
  required TextEditingController dayController,
  required TextEditingController monthController,
  required TextEditingController yearController,
}) {
  if (date == null) {
    dayController.clear();
    monthController.clear();
    yearController.clear();
    return;
  }

  dayController.text = date.day.toString().padLeft(2, '0');
  monthController.text = date.month.toString().padLeft(2, '0');
  yearController.text = date.year.toString();
}

/// Whether a single day digit should auto-pad and advance (4–9 → 04–09).
bool shouldAutoPadBirthDayDigit(int digit) => digit >= 4 && digit <= 9;

/// Whether a single month digit should auto-pad and advance (2–9 → 02–09).
bool shouldAutoPadBirthMonthDigit(int digit) => digit >= 2 && digit <= 9;

/// Validation message for segmented DOB fields.
String? birthDateSegmentsError({
  required String dayText,
  required String monthText,
  required String yearText,
  required bool isEnglish,
  bool requireComplete = true,
}) {
  final allEmpty =
      dayText.isEmpty && monthText.isEmpty && yearText.isEmpty;
  if (allEmpty) {
    return requireComplete
        ? (isEnglish ? 'Enter date of birth' : 'பிறந்த தேதியை உள்ளிடவும்')
        : null;
  }

  final isComplete =
      dayText.length == 2 && monthText.length == 2 && yearText.length == 4;
  if (!isComplete) {
    return requireComplete
        ? (isEnglish
            ? 'Complete day, month, and year'
            : 'நாள், மாதம், வருடம் முழுமையாக உள்ளிடவும்')
        : null;
  }

  return birthDateInputError(
    composeBirthDateText(
      dayText: dayText,
      monthText: monthText,
      yearText: yearText,
    ),
    isEnglish: isEnglish,
    requireComplete: true,
  );
}

/// Day segment formatter (01–31).
class BirthDayFormatter extends TextInputFormatter {
  const BirthDayFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.isEmpty) {
      return const TextEditingValue();
    }
    if (text.length > 2) {
      return oldValue;
    }

    if (text.length == 1) {
      final digit = int.parse(text);
      if (digit > 9) {
        return oldValue;
      }
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    final value = int.parse(text);
    if (value < 1 || value > 31) {
      return oldValue;
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Month segment formatter (01–12).
class BirthMonthFormatter extends TextInputFormatter {
  const BirthMonthFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.isEmpty) {
      return const TextEditingValue();
    }
    if (text.length > 2) {
      return oldValue;
    }

    if (text.length == 1) {
      final digit = int.parse(text);
      if (digit > 9) {
        return oldValue;
      }
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    final value = int.parse(text);
    if (value < 1 || value > 12) {
      return oldValue;
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Year segment formatter (1900 – current year).
class BirthYearFormatter extends TextInputFormatter {
  const BirthYearFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.isEmpty) {
      return const TextEditingValue();
    }
    if (text.length > 4) {
      return oldValue;
    }

    if (text.isNotEmpty) {
      final first = int.parse(text[0]);
      if (first != 1 && first != 2) {
        return oldValue;
      }
    }

    if (text.length >= 2) {
      final prefix = text.substring(0, 2);
      if (prefix != '19' && prefix != '20') {
        return oldValue;
      }
    }

    if (text.length == 4) {
      final year = int.parse(text);
      if (year < 1900 || year > DateTime.now().year) {
        return oldValue;
      }
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Parses 12-hour `HH`, `MM`, and optional `SS` with [isPm] into a time-only [DateTime].
DateTime? parseBirthTime({
  required String hourText,
  required String minuteText,
  String secondText = '',
  required bool isPm,
}) {
  if (hourText.length != 2 || minuteText.length != 2) {
    return null;
  }

  final trimmedSecond = secondText.trim();
  if (trimmedSecond.length > 2) {
    return null;
  }

  final hour12 = int.tryParse(hourText);
  final minute = int.tryParse(minuteText);
  final second = trimmedSecond.isEmpty ? 0 : int.tryParse(trimmedSecond);
  if (hour12 == null || minute == null || second == null) {
    return null;
  }
  if (hour12 < 1 || hour12 > 12 || minute > 59 || second > 59) {
    return null;
  }

  final hour24 = isPm
      ? (hour12 == 12 ? 12 : hour12 + 12)
      : (hour12 == 12 ? 0 : hour12);

  return DateTime(2000, 1, 1, hour24, minute, second);
}

/// 12-hour hour segment (01–12).
class TimeHour12Formatter extends TextInputFormatter {
  const TimeHour12Formatter();
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.isEmpty) {
      return const TextEditingValue();
    }
    if (text.length > 2) {
      return oldValue;
    }

    if (text.length == 1) {
      final digit = int.parse(text);
      if (digit > 9) {
        return oldValue;
      }
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    final value = int.parse(text);
    if (value < 1 || value > 12) {
      return oldValue;
    }
    if (text.startsWith('0') && text.endsWith('0')) {
      return oldValue;
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Minute / second segment (00–59).
class TimeMinuteSecondFormatter extends TextInputFormatter {
  const TimeMinuteSecondFormatter();
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (text.isEmpty) {
      return const TextEditingValue();
    }
    if (text.length > 2) {
      return oldValue;
    }

    if (text.length == 2) {
      final value = int.parse(text);
      if (value > 59) {
        return oldValue;
      }
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

String formatBirthDate(DateTime? date) {
  if (date == null) {
    return '';
  }
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

void formatBirthTimeParts(
  DateTime? time, {
  required void Function(String hour, String minute, String second, bool isPm)
      apply,
}) {
  if (time == null) {
    apply('', '', '', false);
    return;
  }

  final isPm = time.hour >= 12;
  final hour24 = time.hour;
  final hour12 = hour24 == 0
      ? 12
      : hour24 > 12
          ? hour24 - 12
          : hour24;

  apply(
    hour12.toString().padLeft(2, '0'),
    time.minute.toString().padLeft(2, '0'),
    time.second.toString().padLeft(2, '0'),
    isPm,
  );
}
