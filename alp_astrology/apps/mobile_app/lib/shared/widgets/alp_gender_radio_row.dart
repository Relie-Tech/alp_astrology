// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../features/client_management/domain/entities/client.dart';
import '../../theme/alp_brand_colors.dart';
import 'alp_form_widgets.dart';

/// Male / Female radio row for birth forms.
class AlpGenderRadioRow extends StatelessWidget {
  const AlpGenderRadioRow({
    required this.label,
    required this.value,
    required this.isEnglish,
    required this.onChanged,
    super.key,
  });

  final String label;
  final ClientGender value;
  final bool isEnglish;
  final ValueChanged<ClientGender> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AlpFormLabel(text: label),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _GenderRadioOption(
                title: isEnglish ? 'Male' : 'ஆண்',
                gender: ClientGender.male,
                groupValue: value,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GenderRadioOption(
                title: isEnglish ? 'Female' : 'பெண்',
                gender: ClientGender.female,
                groupValue: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GenderRadioOption extends StatelessWidget {
  const _GenderRadioOption({
    required this.title,
    required this.gender,
    required this.groupValue,
    required this.onChanged,
  });

  final String title;
  final ClientGender gender;
  final ClientGender groupValue;
  final ValueChanged<ClientGender> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = groupValue == gender;

    return Material(
      color: selected
          ? AlpBrandColors.primary.withValues(alpha: 0.06)
          : const Color(0xFFFAFAFA),
      borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
      child: InkWell(
        onTap: () => onChanged(gender),
        borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
        child: Container(
          height: AlpFormLayout.fieldMinH,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
            border: Border.all(
              color: selected
                  ? AlpBrandColors.primary
                  : Colors.black.withValues(alpha: 0.1),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Radio<ClientGender>(
                value: gender,
                groupValue: groupValue,
                activeColor: AlpBrandColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                onChanged: (v) {
                  if (v != null) {
                    onChanged(v);
                  }
                },
              ),
              Flexible(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AlpBrandColors.primary
                        : AlpBrandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
