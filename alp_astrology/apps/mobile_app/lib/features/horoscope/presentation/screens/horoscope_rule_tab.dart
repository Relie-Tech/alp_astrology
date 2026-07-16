import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Placeholder tab for ALP horoscope rules (Rule1–Rule5).
class HoroscopeRuleTab extends StatelessWidget {
  const HoroscopeRuleTab({
    required this.ruleNumber,
    super.key,
  });

  final int ruleNumber;

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final label = 'Rule$ruleNumber';

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              isEnglish
                  ? '$label — coming soon'
                  : '$label — விரைவில்',
              textAlign: TextAlign.center,
              style: context.alpFont(const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AlpBrandColors.textSecondary,
              )),
            ),
          ),
        );
      },
    );
  }
}
