import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';
import '../../theme/alp_typography.dart';
import '../utils/pwa_install_helper.dart';

/// Luxury Golden PWA Install Banner for Mobile Web Viewports.
///
/// Displayed on Web browsers when the app is running in a browser tab,
/// encouraging the user to install ALP Astrology as a standalone PWA.
class AlpPwaBanner extends StatefulWidget {
  const AlpPwaBanner({
    required this.isEnglish,
    this.compact = false,
    super.key,
  });

  final bool isEnglish;
  final bool compact;

  @override
  State<AlpPwaBanner> createState() => _AlpPwaBannerState();
}

class _AlpPwaBannerState extends State<AlpPwaBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || _dismissed || isPwaInstalled()) {
      return const SizedBox.shrink();
    }

    final isEn = widget.isEnglish;
    final fontStyle = AlpTypography.forLanguage(isEnglish: isEn);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF9EE),
            const Color(0xFFFFF2D6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AlpBrandColors.homeGold.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Golden Icon Badge
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE05615), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE05615).withValues(alpha: 0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.install_mobile_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Titles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      isEn ? 'Install App (PWA)' : 'சாப்ட்வேராக நிறுவுக (PWA)',
                      style: fontStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF8A3800),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AlpBrandColors.homeGold,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'PWA',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  isEn
                      ? 'Offline-first • Run fullscreen without URL bar'
                      : 'இணையம் இன்றியும் மொபைலில் அதிவேகமாக இயங்கும்',
                  style: fontStyle.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Action Button
          ElevatedButton(
            onPressed: triggerPwaInstall,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE05615),
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(isEn ? 'Install' : 'நிறுவுக'),
          ),

          // Dismiss Button
          InkWell(
            onTap: () => setState(() => _dismissed = true),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close,
                size: 16,
                color: Colors.grey.shade500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
