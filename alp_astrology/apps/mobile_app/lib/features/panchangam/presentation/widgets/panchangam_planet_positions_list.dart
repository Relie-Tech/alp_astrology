import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../horoscope/presentation/mappers/astrology_display_mapper.dart';
import '../../../horoscope/presentation/models/planet_detail_row.dart';
import '../../../horoscope/presentation/utils/sidereal_longitude_formatter.dart';
import 'planet_icon_badge.dart';

/// Graha positions below the Panchangam rasi chart.
class PanchangamPlanetPositionsList extends StatelessWidget {
  const PanchangamPlanetPositionsList({
    required this.rows,
    required this.isEnglish,
    super.key,
  });

  final List<PlanetDetailRow> rows;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AlpBrandColors.homeGoldGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.public,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEnglish
                            ? 'PLANET POSITIONS'
                            : 'கிரக நிலைகள்',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AlpBrandColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isEnglish
                            ? 'Lahiri sidereal · ${rows.length} grahas'
                            : 'லகிரி சைடரியல் · ${rows.length} கிரகங்கள்',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AlpBrandColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.black.withValues(alpha: 0.06)),
          for (var index = 0; index < rows.length; index++) ...[
            _PlanetPositionRow(
              row: rows[index],
              isEnglish: isEnglish,
            ),
            if (index < rows.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: Colors.black.withValues(alpha: 0.05),
              ),
          ],
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _PlanetPositionRow extends StatelessWidget {
  const _PlanetPositionRow({
    required this.row,
    required this.isEnglish,
  });

  final PlanetDetailRow row;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final planetLabel = AstrologyDisplayMapper.planet(
      row.planetName,
      isEnglish: isEnglish,
    );
    final rasiLabel = AstrologyDisplayMapper.sign(row.rasi, isEnglish: isEnglish);
    final nakshatraLabel = row.nakshatra == '—'
        ? '—'
        : AstrologyDisplayMapper.nakshatra(row.nakshatra, isEnglish: isEnglish);
    final longitude = row.longitude == null
        ? '—'
        : SiderealLongitudeFormatter.format(row.longitude!);
    final padaLabel = isEnglish ? 'Pada' : 'பாதம்';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlanetIconBadge.build(row.planetName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        planetLabel,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AlpBrandColors.textPrimary,
                        ),
                      ),
                    ),
                    _MotionBadge(isRetrograde: row.isRetrograde),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '$rasiLabel · $nakshatraLabel · $padaLabel ${row.padaLabel}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AlpBrandColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  longitude,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.textPrimary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MotionBadge extends StatelessWidget {
  const _MotionBadge({required this.isRetrograde});

  final bool isRetrograde;

  @override
  Widget build(BuildContext context) {
    final color = isRetrograde
        ? const Color(0xFFC62828)
        : const Color(0xFF2E7D32);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        isRetrograde ? 'R' : 'D',
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
