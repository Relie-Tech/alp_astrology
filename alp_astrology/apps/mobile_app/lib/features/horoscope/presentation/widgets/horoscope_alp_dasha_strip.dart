import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../theme/alp_typography.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../../purchase/presentation/pages/purchase_page.dart';
import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../mappers/alp_dasha_display_mapper.dart';
import '../providers/horoscope_alp_boundary_provider.dart';

/// Tappable orange ALP dasha hierarchy strip between the rasi chart and Hora row.
class HoroscopeAlpDashaStrip extends ConsumerWidget {
  const HoroscopeAlpDashaStrip({
    required this.result,
    required this.birthDetails,
    required this.eventMoment,
    required this.isEnglish,
    this.onTap,
    super.key,
  });

  final HoroscopeResult result;
  final BirthDetails birthDetails;
  final DateTime eventMoment;
  final bool isEnglish;
  final VoidCallback? onTap;

  static const LinearGradient _gradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: <Color>[
      Color(0xFFE36200),
      Color(0xFFFDC64F),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lagnaLongitude = result.lagnamResult.longitude;
    if (lagnaLongitude == null) {
      return const SizedBox.shrink();
    }

    final bodyFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    final query = HoroscopeAlpBoundaryQuery(
      birthDetails: birthDetails,
      eventMoment: eventMoment,
      birthLagnaLongitude: lagnaLongitude,
    );
    final window = ref.watch(horoscopeAlpBoundaryProvider(query));
    final isPaid = isPaidVersionNotifier.value;
    final path = AlpDashaDisplayMapper.pathValue(
      window: window,
      eventMoment: eventMoment,
      isEnglish: isEnglish,
      isPaid: isPaid,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isPaid
            ? onTap
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEnglish
                          ? 'ALP Dasha deep breakdown is only available in paid version'
                          : 'ALP தசா விரிவு Paid பதிப்பில் மட்டுமே கிடைக்கும்',
                    ),
                    action: SnackBarAction(
                      label: isEnglish ? 'Upgrade' : 'மேம்படுத்து',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PurchasePage(),
                        ),
                      ),
                    ),
                  ),
                );
              },
        child: Ink(
          decoration: BoxDecoration(
            gradient: _gradient,
            border: Border(
              left: BorderSide(
                color: Colors.black.withValues(alpha: 0.18),
                width: 2,
              ),
              right: BorderSide(
                color: Colors.black.withValues(alpha: 0.18),
                width: 2,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ALP',
                      textAlign: TextAlign.center,
                      style: bodyFont.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.45,
                        color: Colors.white,
                        height: 1.2,
                        shadows: const [
                          Shadow(
                            color: Color(0x33000000),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    if (onTap != null) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.touch_app_outlined,
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  path,
                  textAlign: TextAlign.center,
                  style: bodyFont.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.35,
                    shadows: const [
                      Shadow(
                        color: Color(0x40000000),
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
