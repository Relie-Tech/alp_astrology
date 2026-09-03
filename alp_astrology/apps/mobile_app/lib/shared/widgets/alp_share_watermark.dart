import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/constants.dart';
import '../../theme/alp_brand_colors.dart';

/// Faint diagonal "ALP Astrology" mark for shared PNG reports.
class AlpShareWatermark extends StatelessWidget {
  const AlpShareWatermark({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Transform.rotate(
                angle: -0.55,
                child: Opacity(
                  opacity: 0.14,
                  child: Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: AlpBrandColors.homeGold,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Visible brand line for the bottom of share images.
class AlpShareBrandFooter extends StatelessWidget {
  const AlpShareBrandFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppConstants.appName,
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AlpBrandColors.homeGold,
        letterSpacing: 0.8,
      ),
    );
  }
}
