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
                  opacity: 0.12,
                  child: Text(
                    'Akshaya Lagna Paddati Mobile app',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: AlpBrandColors.homeGold,
                      letterSpacing: 1.2,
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

/// Classical ALP Inventor & Astrologer signature footer matching reference software.
class AlpShareInventorFooter extends StatelessWidget {
  const AlpShareInventorFooter({super.key});

  @override
  Widget build(BuildContext context) {
    const nameStyle = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w800,
      color: Colors.black87,
      letterSpacing: 0.3,
    );
    const roleStyle = TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      color: Colors.black87,
      height: 1.25,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(
          height: 1,
          thickness: 1,
          color: Colors.black26,
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('S.POTHUVUDAIMOORTHY', style: nameStyle),
                  SizedBox(height: 2),
                  Text('ALP Inventor', style: roleStyle),
                ],
              ),
            ),
            const Text(
              'ALP Astrologer',
              textAlign: TextAlign.right,
              style: roleStyle,
            ),
          ],
        ),
      ],
    );
  }
}
