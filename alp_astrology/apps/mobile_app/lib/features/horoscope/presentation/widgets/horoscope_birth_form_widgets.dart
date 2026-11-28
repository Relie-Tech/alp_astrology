import 'package:flutter/material.dart';

import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../client_management/domain/entities/client.dart';
import '../../../location/presentation/widgets/location_picker_section.dart';

/// Compact layout tokens for the horoscope birth form (fits one screen).
abstract final class HoroscopeFormLayout {
  static const double fieldGap = 10;
  static const double sectionGap = 12;
  static const double cardRadius = 16;
  static const double cardPadding = 14;
  static const double fieldMinH = 40;
}

/// Premium single-card shell — matches home cream + gold styling.
class HoroscopePremiumFormShell extends StatelessWidget {
  const HoroscopePremiumFormShell({
    required this.isEnglish,
    required this.child,
    super.key,
  });

  final bool isEnglish;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HoroscopeFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HoroscopeFormLayout.cardRadius),
        child: ColoredBox(
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AlpBrandColors.primaryGradient,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoroscopeFormLayout.cardPadding,
                  10,
                  HoroscopeFormLayout.cardPadding,
                  HoroscopeFormLayout.cardPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AlpBrandColors.homeCream,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AlpBrandColors.homeGoldBorder,
                              width: 1.1,
                            ),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: AlpBrandColors.homeGold,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isEnglish
                                ? 'Enter birth details'
                                : 'பிறப்பு விவரங்கள் உள்ளிடவும்',
                            style: AlpTypography.forLanguage(
                              isEnglish: isEnglish,
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AlpBrandColors.homeGold,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: HoroscopeFormLayout.sectionGap),
                    child,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// In-card section divider with label.
class HoroscopeFormSectionDivider extends StatelessWidget {
  const HoroscopeFormSectionDivider({
    required this.title,
    required this.isEnglish,
    super.key,
  });

  final String title;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              height: 1,
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              title.toUpperCase(),
              style: AlpTypography.forLanguage(
                isEnglish: isEnglish,
                textStyle: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: AlpBrandColors.homeGoldLight,
                ),
              ),
            ),
          ),
          Expanded(
            child: Divider(
              height: 1,
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact gender selector — premium segment chips (no radio clutter).
class HoroscopeGenderField extends StatelessWidget {
  const HoroscopeGenderField({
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
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: AlpFormSegmentChip(
                label: isEnglish ? 'Male' : 'ஆண்',
                icon: Icons.male_rounded,
                selected: value == ClientGender.male,
                dense: true,
                onTap: () => onChanged(ClientGender.male),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AlpFormSegmentChip(
                label: isEnglish ? 'Female' : 'பெண்',
                icon: Icons.female_rounded,
                selected: value == ClientGender.female,
                dense: true,
                onTap: () => onChanged(ClientGender.female),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Birth place picker section.
class HoroscopeBirthPlaceSection extends StatelessWidget {
  const HoroscopeBirthPlaceSection({
    required this.isEnglish,
    this.compact = false,
    super.key,
  });

  final bool isEnglish;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LocationPickerSection(
      isEnglish: isEnglish,
      compact: compact,
    );
  }
}
