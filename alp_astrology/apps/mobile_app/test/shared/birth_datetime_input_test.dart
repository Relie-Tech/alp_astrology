import 'package:alp_mobile_app/shared/utils/birth_datetime_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseBirthDate', () {
    test('parses valid DD/MM/YYYY', () {
      final date = parseBirthDate('15/05/1990');
      expect(date, DateTime(1990, 5, 15));
    });

    test('rejects invalid calendar date', () {
      expect(parseBirthDate('31/02/1990'), isNull);
    });

    test('rejects incomplete input', () {
      expect(parseBirthDate('15/05/90'), isNull);
    });

    test('rejects impossible day', () {
      expect(parseBirthDate('90/12/1974'), isNull);
    });

    test('rejects future date', () {
      expect(parseBirthDate('01/01/2099'), isNull);
    });
  });

  group('isValidBirthDateDigits', () {
    test('rejects day above 31 while typing', () {
      expect(isValidBirthDateDigits('90'), isFalse);
      expect(isValidBirthDateDigits('09'), isTrue);
      expect(isValidBirthDateDigits('26'), isTrue);
    });

    test('rejects invalid month while typing', () {
      expect(isValidBirthDateDigits('2613'), isFalse);
      expect(isValidBirthDateDigits('2612'), isTrue);
    });

    test('rejects invalid calendar date when complete', () {
      expect(isValidBirthDateDigits('31021990'), isFalse);
      expect(isValidBirthDateDigits('29022023'), isFalse);
      expect(isValidBirthDateDigits('15051990'), isTrue);
    });
  });

  group('birth date segments', () {
    test('parses segmented values', () {
      final date = parseBirthDateSegments(
        dayText: '09',
        monthText: '07',
        yearText: '1976',
      );
      expect(date, DateTime(1976, 7, 9));
    });

    test('auto-pad helpers', () {
      expect(shouldAutoPadBirthDayDigit(9), isTrue);
      expect(shouldAutoPadBirthDayDigit(3), isFalse);
      expect(shouldAutoPadBirthMonthDigit(7), isTrue);
      expect(shouldAutoPadBirthMonthDigit(1), isFalse);
    });
  });

  group('birthDateInputError', () {
    test('flags invalid complete date', () {
      expect(
        birthDateInputError('90/12/1974', isEnglish: true),
        'Invalid date',
      );
    });
  });

  group('parseBirthTime', () {
    test('parses 12-hour AM time with seconds', () {
      final time = parseBirthTime(
        hourText: '06',
        minuteText: '30',
        secondText: '45',
        isPm: false,
      );
      expect(time?.hour, 6);
      expect(time?.minute, 30);
      expect(time?.second, 45);
    });

    test('parses time when seconds is empty or omitted', () {
      final time = parseBirthTime(
        hourText: '06',
        minuteText: '30',
        secondText: '',
        isPm: false,
      );
      expect(time?.hour, 6);
      expect(time?.minute, 30);
      expect(time?.second, 0);
    });

    test('parses 12 PM as noon', () {
      final time = parseBirthTime(
        hourText: '12',
        minuteText: '00',
        secondText: '00',
        isPm: true,
      );
      expect(time?.hour, 12);
    });

    test('parses 12 AM as midnight', () {
      final time = parseBirthTime(
        hourText: '12',
        minuteText: '00',
        secondText: '00',
        isPm: false,
      );
      expect(time?.hour, 0);
    });

    test('rejects partial segments', () {
      expect(
        parseBirthTime(
          hourText: '6',
          minuteText: '30',
          secondText: '00',
          isPm: false,
        ),
        isNull,
      );
    });
  });
}
