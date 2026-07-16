import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';

import '../../../../theme/alp_brand_colors.dart';

/// Welcome lines below header — reference typography, our bilingual copy.
class AlpHomeWelcome extends StatelessWidget {
  const AlpHomeWelcome({
    required this.isEnglish,
    super.key,
  });

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final taglineStyle = AlpTypography.english().copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.4,
      color: AlpBrandColors.homeGoldLight,
    );

    final titleStyle = AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
      fontSize: isEnglish ? 21 : 20,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: AlpBrandColors.homeGold,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Akshaya Lagna Paddati', style: taglineStyle),
        const SizedBox(height: 2),
        Text(
          isEnglish ? 'Welcome to ALP Astrology' : 'ALP ஜோதிடத்திற்கு வருக',
          textAlign: TextAlign.center,
          style: titleStyle.copyWith(height: 1.05),
        ),
        const SizedBox(height: 2),
      ],
    );
  }
}
