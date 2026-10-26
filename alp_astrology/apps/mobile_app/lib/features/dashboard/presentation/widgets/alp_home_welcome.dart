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
    final titleStyle = AlpTypography.headlineTitle(isEnglish: isEnglish).copyWith(
      fontSize: isEnglish ? 22 : 21,
      fontWeight: FontWeight.w700,
      color: AlpBrandColors.textPrimary,
    );

    return Text(
      isEnglish ? 'Akshaya Lagna Paddhati' : 'அட்சய லக்ன பத்ததி',
      textAlign: TextAlign.left,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
  }
}
