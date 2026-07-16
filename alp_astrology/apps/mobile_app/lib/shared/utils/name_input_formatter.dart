import 'package:flutter/services.dart';

/// Uppercases the first Latin letter in the name and after each space.
class NameWordCapitalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = _capitalizeNameWords(newValue.text);
    if (formatted == newValue.text) {
      return newValue;
    }

    return newValue.copyWith(
      text: formatted,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }

  static String _capitalizeNameWords(String text) {
    if (text.isEmpty) {
      return text;
    }

    final buffer = StringBuffer();
    var capitalizeNext = true;

    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      if (capitalizeNext && _isAsciiLowercase(rune)) {
        buffer.writeCharCode(rune - 32);
        capitalizeNext = false;
      } else {
        buffer.write(char);
        if (_isAsciiLetter(rune)) {
          capitalizeNext = false;
        } else if (char == ' ') {
          capitalizeNext = true;
        }
      }
    }

    return buffer.toString();
  }

  static bool _isAsciiLowercase(int rune) => rune >= 0x61 && rune <= 0x7A;

  static bool _isAsciiLetter(int rune) =>
      (rune >= 0x41 && rune <= 0x5A) || _isAsciiLowercase(rune);
}
