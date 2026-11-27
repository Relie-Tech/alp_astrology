import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:alp_mobile_app/theme/alp_typography.dart';
import '../../theme/alp_brand_colors.dart';
import '../utils/birth_datetime_input.dart';
import 'alp_form_widgets.dart';
import 'alp_premium_form_scope.dart';

/// Segmented birth date input: day, month, and year with smart auto-advance.
class AlpBirthDateInput extends StatefulWidget {
  const AlpBirthDateInput({
    required this.label,
    required this.dayController,
    required this.monthController,
    required this.yearController,
    required this.isEnglish,
    this.errorText,
    this.onChanged,
    this.compact = false,
    super.key,
  });

  final String label;
  final TextEditingController dayController;
  final TextEditingController monthController;
  final TextEditingController yearController;
  final bool isEnglish;
  final String? errorText;
  final VoidCallback? onChanged;
  final bool compact;

  @override
  State<AlpBirthDateInput> createState() => _AlpBirthDateInputState();
}

class _AlpBirthDateInputState extends State<AlpBirthDateInput> {
  final _dayFocus = FocusNode();
  final _monthFocus = FocusNode();
  final _yearFocus = FocusNode();

  @override
  void dispose() {
    _dayFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    super.dispose();
  }

  void _notifyChanged() => widget.onChanged?.call();

  void _setSegmentText(TextEditingController controller, String text) {
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _advanceFromDay(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 1) {
      final digit = int.tryParse(digits);
      if (digit != null && shouldAutoPadBirthDayDigit(digit)) {
        final padded = digit.toString().padLeft(2, '0');
        _setSegmentText(widget.dayController, padded);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _monthFocus.requestFocus();
          }
        });
        _notifyChanged();
        return;
      }
    }

    if (digits.length == 2) {
      final day = int.tryParse(digits);
      if (day != null && day >= 1 && day <= 31) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _monthFocus.requestFocus();
          }
        });
      }
    }
    _notifyChanged();
  }

  void _advanceFromMonth(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 1) {
      final digit = int.tryParse(digits);
      if (digit != null && shouldAutoPadBirthMonthDigit(digit)) {
        final padded = digit.toString().padLeft(2, '0');
        _setSegmentText(widget.monthController, padded);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _yearFocus.requestFocus();
          }
        });
        _notifyChanged();
        return;
      }
    }

    if (digits.length == 2) {
      final month = int.tryParse(digits);
      if (month != null && month >= 1 && month <= 12) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _yearFocus.requestFocus();
          }
        });
      }
    }
    _notifyChanged();
  }

  void _advanceFromYear(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 4) {
      _yearFocus.unfocus();
    }
    _notifyChanged();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? Colors.red.shade400
        : AlpPremiumFormScope.borderColor(context);
    final focusedBorderColor = hasError
        ? Colors.red.shade400
        : AlpPremiumFormScope.focusColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: widget.label),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: widget.compact ? 8 : 12),
              child: Icon(
                Icons.calendar_month_outlined,
                size: widget.compact ? 18 : AlpFormLayout.iconSize,
                color: AlpPremiumFormScope.iconColor(context),
              ),
            ),
            SizedBox(width: widget.compact ? 8 : 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _BirthDateSegment(
                          hint: 'DD',
                          controller: widget.dayController,
                          focusNode: _dayFocus,
                          nextFocusNode: _monthFocus,
                          maxLength: 2,
                          inputFormatters: const [BirthDayFormatter()],
                          onChanged: _advanceFromDay,
                          borderColor: borderColor,
                          focusedBorderColor: focusedBorderColor,
                          dense: widget.compact,
                        ),
                      ),
                      _DateSeparator(compact: widget.compact),
                      Expanded(
                        flex: 2,
                        child: _BirthDateSegment(
                          hint: 'MM',
                          controller: widget.monthController,
                          focusNode: _monthFocus,
                          previousFocusNode: _dayFocus,
                          nextFocusNode: _yearFocus,
                          maxLength: 2,
                          inputFormatters: const [BirthMonthFormatter()],
                          onChanged: _advanceFromMonth,
                          borderColor: borderColor,
                          focusedBorderColor: focusedBorderColor,
                          dense: widget.compact,
                        ),
                      ),
                      _DateSeparator(compact: widget.compact),
                      Expanded(
                        flex: 3,
                        child: _BirthDateSegment(
                          hint: 'YYYY',
                          controller: widget.yearController,
                          focusNode: _yearFocus,
                          previousFocusNode: _monthFocus,
                          maxLength: 4,
                          inputFormatters: const [BirthYearFormatter()],
                          onChanged: _advanceFromYear,
                          borderColor: borderColor,
                          focusedBorderColor: focusedBorderColor,
                          dense: widget.compact,
                        ),
                      ),
                    ],
                  ),
                  if (!widget.compact) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _SegmentCaption(
                            text: widget.isEnglish ? 'Day' : 'நாள்',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: _SegmentCaption(
                            text: widget.isEnglish ? 'Month' : 'மாதம்',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 3,
                          child: _SegmentCaption(
                            text: widget.isEnglish ? 'Year' : 'வருடம்',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.isEnglish
                          ? 'Tip: type 9 for 09 — wait for 2 digits on 1, 2, 3'
                          : 'உதா: 9 என்றால் 09 ஆகும் — 1, 2, 3-க்கு 2 இலக்கம் காத்திருக்கவும்',
                      style: context.alpFont(TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color:
                            AlpBrandColors.textSecondary.withValues(alpha: 0.85),
                        height: 1.3,
                      )),
                    ),
                  ],
                  if (hasError) ...[
                    SizedBox(height: widget.compact ? 4 : 6),
                    Text(
                      widget.errorText!,
                      style: context.alpFont(TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.shade700,
                      )),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 2 : 4),
      child: Text(
        '/',
        style: context.alpFont(TextStyle(
          fontSize: compact ? 14 : 18,
          fontWeight: FontWeight.w700,
          color: AlpBrandColors.textSecondary,
        )),
      ),
    );
  }
}

class _SegmentCaption extends StatelessWidget {
  const _SegmentCaption({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: context.alpFont(TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AlpBrandColors.textSecondary.withValues(alpha: 0.8),
      )),
    );
  }
}

class _BirthDateSegment extends StatelessWidget {
  const _BirthDateSegment({
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.maxLength,
    required this.inputFormatters,
    required this.onChanged,
    required this.borderColor,
    required this.focusedBorderColor,
    this.previousFocusNode,
    this.nextFocusNode,
    this.dense = false,
  });

  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? previousFocusNode;
  final FocusNode? nextFocusNode;
  final int maxLength;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String> onChanged;
  final Color borderColor;
  final Color focusedBorderColor;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: dense ? 38.0 : AlpFormLayout.fieldMinH,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.backspace &&
              controller.text.isEmpty &&
              previousFocusNode != null) {
            previousFocusNode!.requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: false,
            signed: false,
          ),
          enableSuggestions: false,
          autocorrect: false,
          textAlign: TextAlign.center,
          maxLength: maxLength,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            ...inputFormatters,
          ],
          onChanged: onChanged,
          textInputAction:
              nextFocusNode == null ? TextInputAction.done : TextInputAction.next,
          onFieldSubmitted: (_) => nextFocusNode?.requestFocus(),
          style: context.alpFont(TextStyle(
            fontSize: dense ? 14 : 16,
            fontWeight: FontWeight.w600,
          )),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: context.alpFont(TextStyle(
              color: AlpBrandColors.textSecondary.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
              fontSize: dense ? 12.5 : 14,
            )),
            filled: true,
            fillColor: AlpPremiumFormScope.fieldFill(context),
            contentPadding: EdgeInsets.symmetric(
              horizontal: dense ? 4 : 8,
              vertical: dense ? 6 : 10,
            ),
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(
                color: focusedBorderColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
