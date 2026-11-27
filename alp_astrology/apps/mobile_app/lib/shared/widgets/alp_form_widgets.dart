import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter/services.dart';

import '../../theme/alp_brand_colors.dart';
import 'alp_premium_form_scope.dart';
import '../utils/birth_datetime_input.dart';

/// Shared form layout tokens (preferences / horoscope forms).
abstract final class AlpFormLayout {
  static const double pageH = 16;
  static const double sectionGap = 12;
  static const double fieldGap = 8;
  static const double cardPad = 12;
  static const double cardRadius = 14;
  static const double fieldRadius = 10;
  static const double fieldMinH = 40;
  static const double iconSize = 20;
}

class AlpFormSection extends StatelessWidget {
  const AlpFormSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: context.alpFont(TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: AlpBrandColors.textSecondary,
            )),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AlpFormLayout.cardPad),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }
}

class AlpFormLabel extends StatelessWidget {
  const AlpFormLabel({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.alpFont(TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AlpPremiumFormScope.labelColor(context),
      )),
    );
  }
}

class AlpFormTextField extends StatelessWidget {
  const AlpFormTextField({
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.maxLength,
    this.errorText,
    this.textAlign = TextAlign.start,
    this.readOnly = false,
    this.dense = false,
    super.key,
  });

  final String label;
  final String hint;
  final IconData prefixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final int? maxLength;
  final String? errorText;
  final TextAlign textAlign;
  final bool readOnly;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final verticalPad = dense ? 7.0 : 12.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: label),
        const SizedBox(height: 4),
        Container(
          constraints: BoxConstraints(minHeight: dense ? 38.0 : AlpFormLayout.fieldMinH),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            onChanged: onChanged,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            textCapitalization: textCapitalization,
            maxLength: maxLength,
            textAlign: textAlign,
            readOnly: readOnly,
            style: context.alpFont(TextStyle(
              fontSize: dense ? 13.5 : 14.0,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textPrimary,
            )),
            decoration: InputDecoration(
              isDense: dense,
              hintText: hint,
              hintStyle: context.alpFont(TextStyle(
                fontSize: dense ? 13 : 14,
                color: AlpBrandColors.textSecondary.withValues(alpha: 0.55),
                fontWeight: FontWeight.w500,
              )),
              prefixIcon: Icon(
                prefixIcon,
                size: AlpFormLayout.iconSize,
                color: AlpPremiumFormScope.iconColor(context),
              ),
              filled: true,
              fillColor: AlpPremiumFormScope.fieldFill(context),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: verticalPad,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
                borderSide: BorderSide(
                  color: AlpPremiumFormScope.borderColor(context).withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
                borderSide: BorderSide(
                  color: errorText == null
                      ? AlpPremiumFormScope.focusColor(context)
                      : Colors.red.shade400,
                  width: 1.5,
                ),
              ),
              errorText: errorText,
              errorStyle: context.alpFont(TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.red.shade700,
              )),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
                borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AlpFormReadOnlyField extends StatelessWidget {
  const AlpFormReadOnlyField({
    required this.label,
    required this.value,
    required this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: label),
        const SizedBox(height: 6),
        Container(
          height: AlpFormLayout.fieldMinH,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: AlpFormLayout.iconSize,
                color: AlpBrandColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value.isEmpty ? '—' : value,
                  style: context.alpFont(TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: value.isEmpty
                        ? AlpBrandColors.textSecondary
                        : AlpBrandColors.textPrimary,
                  )),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AlpFormDropdownField extends StatelessWidget {
  const AlpFormDropdownField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.icon,
    required this.onTap,
    this.enabled = true,
    this.loading = false,
    this.dense = false,
    super.key,
  });

  final String label;
  final String? value;
  final String placeholder;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool loading;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final display = value?.isNotEmpty == true ? value! : placeholder;
    final isPlaceholder = value?.isNotEmpty != true;
    final canTap = enabled && !loading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: label),
        const SizedBox(height: 6),        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: canTap ? onTap : null,
          child: Container(
            height: dense ? 44.0 : AlpFormLayout.fieldMinH,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: canTap
                  ? AlpPremiumFormScope.fieldFill(context)
                  : AlpPremiumFormScope.fieldFillDisabled(context),
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              border: Border.all(
                color: AlpPremiumFormScope.borderColor(context),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: AlpFormLayout.iconSize,
                  color: AlpPremiumFormScope.iconColor(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.alpFont(TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isPlaceholder
                          ? AlpBrandColors.textSecondary
                              .withValues(alpha: 0.7)
                          : AlpBrandColors.textPrimary,
                    )),
                  ),
                ),
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AlpBrandColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AlpFormTimeOfBirthInput extends StatefulWidget {
  const AlpFormTimeOfBirthInput({
    required this.label,
    required this.hourController,
    required this.minuteController,
    required this.secondController,
    required this.isPm,
    required this.onPeriodChanged,
    this.compact = false,
    super.key,
  });

  final String label;
  final TextEditingController hourController;
  final TextEditingController minuteController;
  final TextEditingController secondController;
  final bool isPm;
  final ValueChanged<bool> onPeriodChanged;
  final bool compact;

  @override
  State<AlpFormTimeOfBirthInput> createState() =>
      _AlpFormTimeOfBirthInputState();
}

class _AlpFormTimeOfBirthInputState extends State<AlpFormTimeOfBirthInput> {
  final _hourFocus = FocusNode();
  final _minuteFocus = FocusNode();
  final _secondFocus = FocusNode();

  @override
  void dispose() {
    _hourFocus.dispose();
    _minuteFocus.dispose();
    _secondFocus.dispose();
    super.dispose();
  }

  void _advanceFromHour(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 1) {
      final digit = int.tryParse(digits);
      if (digit != null && digit >= 2 && digit <= 9) {
        final padded = digit.toString().padLeft(2, '0');
        widget.hourController.value = TextEditingValue(
          text: padded,
          selection: TextSelection.collapsed(offset: padded.length),
        );
        _minuteFocus.requestFocus();
        return;
      }
    }
    if (digits.length == 2) {
      _minuteFocus.requestFocus();
    }
  }

  void _advanceFromMinuteSecond(String value, FocusNode next) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 1) {
      final digit = int.tryParse(digits);
      if (digit != null && digit >= 6 && digit <= 9) {
        final padded = digit.toString().padLeft(2, '0');
        final controller = next == _secondFocus
            ? widget.minuteController
            : widget.secondController;
        controller.value = TextEditingValue(
          text: padded,
          selection: TextSelection.collapsed(offset: padded.length),
        );
        next.requestFocus();
        return;
      }
    }
    if (digits.length == 2) {
      next.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeRow = Row(
      children: [
        Expanded(
          child: _AlpFormTimeSegment(
            hint: 'HH',
            controller: widget.hourController,
            focusNode: _hourFocus,
            nextFocusNode: _minuteFocus,
            inputFormatters: const [TimeHour12Formatter()],
            onChanged: _advanceFromHour,
            dense: widget.compact,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 3 : 5),
          child: Text(
            ':',
            style: context.alpFont(TextStyle(
              fontSize: widget.compact ? 14 : 16,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textSecondary,
            )),
          ),
        ),
        Expanded(
          child: _AlpFormTimeSegment(
            hint: 'MM',
            controller: widget.minuteController,
            focusNode: _minuteFocus,
            previousFocusNode: _hourFocus,
            nextFocusNode: _secondFocus,
            inputFormatters: const [TimeMinuteSecondFormatter()],
            onChanged: (value) =>
                _advanceFromMinuteSecond(value, _secondFocus),
            dense: widget.compact,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: widget.compact ? 3 : 5),
          child: Text(
            ':',
            style: context.alpFont(TextStyle(
              fontSize: widget.compact ? 14 : 16,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textSecondary,
            )),
          ),
        ),
        Expanded(
          child: _AlpFormTimeSegment(
            hint: 'SS',
            controller: widget.secondController,
            focusNode: _secondFocus,
            previousFocusNode: _minuteFocus,
            inputFormatters: const [TimeMinuteSecondFormatter()],
            onChanged: (value) {
              final digits = value.replaceAll(RegExp(r'\D'), '');
              if (digits.length == 1) {
                final digit = int.tryParse(digits);
                if (digit != null && digit >= 6 && digit <= 9) {
                  final padded = digit.toString().padLeft(2, '0');
                  widget.secondController.value = TextEditingValue(
                    text: padded,
                    selection:
                        TextSelection.collapsed(offset: padded.length),
                  );
                  _secondFocus.unfocus();
                }
              } else if (digits.length == 2) {
                _secondFocus.unfocus();
              }
            },
            dense: widget.compact,
          ),
        ),
      ],
    );

    final periodRow = Row(
      children: [
        Expanded(
          child: AlpFormSegmentChip(
            label: 'AM',
            selected: !widget.isPm,
            dense: widget.compact,
            onTap: () => widget.onPeriodChanged(false),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: AlpFormSegmentChip(
            label: 'PM',
            selected: widget.isPm,
            dense: widget.compact,
            onTap: () => widget.onPeriodChanged(true),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: widget.label),
        const SizedBox(height: 6),
        if (widget.compact)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: timeRow),
              const SizedBox(width: 8),
              Expanded(flex: 3, child: periodRow),
            ],
          )
        else ...[
          timeRow,
          const SizedBox(height: 10),
          periodRow,
        ],
      ],
    );
  }
}

class _AlpFormTimeSegment extends StatelessWidget {
  const _AlpFormTimeSegment({
    required this.hint,
    required this.controller,
    required this.focusNode,
    this.previousFocusNode,
    this.nextFocusNode,
    required this.inputFormatters,
    required this.onChanged,
    this.dense = false,
  });

  final String hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? previousFocusNode;
  final FocusNode? nextFocusNode;
  final List<TextInputFormatter> inputFormatters;
  final ValueChanged<String> onChanged;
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
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 2,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            ...inputFormatters,
          ],
          onChanged: onChanged,
          textInputAction: nextFocusNode == null
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: (_) => nextFocusNode?.requestFocus(),
          style: context.alpFont(TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          )),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: context.alpFont(TextStyle(
              color: AlpBrandColors.textSecondary.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
            )),
            filled: true,
            fillColor: AlpPremiumFormScope.fieldFill(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(
                color: AlpPremiumFormScope.borderColor(context),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(
                color: AlpPremiumFormScope.borderColor(context),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
              borderSide: BorderSide(
                color: AlpPremiumFormScope.focusColor(context),
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AlpFormSegmentChip extends StatelessWidget {
  const AlpFormSegmentChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.dense = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final premium = AlpPremiumFormScope.isPremium(context);
    final accent = premium ? AlpBrandColors.homeGold : AlpBrandColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: dense ? 7 : 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? accent
                  : (premium
                      ? AlpBrandColors.homeGoldBorder
                      : Colors.black.withValues(alpha: 0.12)),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: dense ? 16 : 18,
                    color: selected ? accent : AlpBrandColors.textSecondary,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.alpFont(TextStyle(
                    fontSize: dense ? 12.5 : 13.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? accent
                        : AlpBrandColors.textPrimary,
                  )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
