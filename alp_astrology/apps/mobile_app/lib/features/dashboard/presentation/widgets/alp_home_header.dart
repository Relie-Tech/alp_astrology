import 'package:flutter/material.dart';

import '../../../../shared/assets/alp_assets.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_neumorphism.dart';
import 'alp_home_layout.dart';

/// Orange gradient header with centred logo — curved into cream content below.
class AlpHomeHeader extends StatelessWidget {
  const AlpHomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = AlpResponsive.viewPaddingOf(context).top;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight = screenHeight * AlpHomeLayout.headerHeightFraction;

    return SizedBox(
      height: headerHeight,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AlpBrandColors.primaryGradientVertical,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(AlpHomeLayout.headerBottomRadius),
            bottomRight: Radius.circular(AlpHomeLayout.headerBottomRadius),
          ),
          boxShadow: AlpBrandColors.bannerShadow,
        ),
        child: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final byWidth =
                  constraints.maxWidth * AlpHomeLayout.logoWidthFraction;
              final byHeight =
                  constraints.maxHeight * AlpHomeLayout.logoHeightFraction;
              final logoSize = (byWidth < byHeight ? byWidth : byHeight).clamp(
                AlpHomeLayout.logoMinSize,
                AlpHomeLayout.logoMaxSize,
              );

              return Center(
                child: SizedBox(
                  width: logoSize,
                  height: logoSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AlpNeumorphism.embossedDiscOnGradient,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        logoSize * AlpHomeLayout.logoDiscPaddingFraction,
                      ),
                      child: AlpLogoImage(
                        width: logoSize,
                        height: logoSize,
                        errorIconSize: logoSize * 0.48,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
