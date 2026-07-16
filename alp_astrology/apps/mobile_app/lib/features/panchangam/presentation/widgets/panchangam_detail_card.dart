import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Visual tone for grouped Panchangam cards.
enum PanchangamCardVariant {
  neutral,
  inauspicious,
  auspicious,
}

/// One labelled row inside a Panchangam detail card.
class PanchangamDetailRow {
  const PanchangamDetailRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.isActive = false,
  });

  final String label;
  final String value;
  final String? subtitle;
  final bool isActive;
}

/// Premium card with stacked Panchangam rows.
class PanchangamDetailCard extends StatelessWidget {
  const PanchangamDetailCard({
    required this.title,
    required this.rows,
    required this.isEnglish,
    this.variant = PanchangamCardVariant.neutral,
    super.key,
  });

  final String title;
  final List<PanchangamDetailRow> rows;
  final bool isEnglish;
  final PanchangamCardVariant variant;

  Color get _backgroundColor {
    switch (variant) {
      case PanchangamCardVariant.inauspicious:
        return const Color(0xFFFFF8F8);
      case PanchangamCardVariant.auspicious:
        return const Color(0xFFF4FBF6);
      case PanchangamCardVariant.neutral:
        return Colors.white;
    }
  }

  Color get _borderColor {
    switch (variant) {
      case PanchangamCardVariant.inauspicious:
        return const Color(0xFFFFCDD2);
      case PanchangamCardVariant.auspicious:
        return const Color(0xFFC8E6C9);
      case PanchangamCardVariant.neutral:
        return AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: _borderColor),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              title.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AlpBrandColors.homeGold,
              ),
            ),
          ),
          Divider(height: 1, color: _borderColor.withValues(alpha: 0.8)),
          for (var index = 0; index < rows.length; index++) ...[
            _RowContent(row: rows[index], isEnglish: isEnglish),
            if (index < rows.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: _borderColor.withValues(alpha: 0.6),
              ),
          ],
        ],
      ),
    );
  }
}

class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.row,
    required this.isEnglish,
  });

  final PanchangamDetailRow row;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: row.isActive
          ? BoxDecoration(
              color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.15),
              border: Border(
                left: BorderSide(color: AlpBrandColors.homeGold, width: 3),
              ),
            )
          : null,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row.label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AlpBrandColors.homeGold,
                    height: 1.2,
                  ),
                ),
              ),
              if (row.isActive) _ActiveBadge(isEnglish: isEnglish),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            row.value,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
              height: 1.3,
            ),
          ),
          if (row.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              row.subtitle!,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AlpBrandColors.textSecondary,
                height: 1.25,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: AlpBrandColors.homeGoldGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isEnglish ? 'Now' : 'இப்போது',
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

/// Thin note strip below Panchangam sections.
class PanchangamNoteBanner extends StatelessWidget {
  const PanchangamNoteBanner({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder,
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AlpBrandColors.textSecondary,
          height: 1.35,
        ),
      ),
    );
  }
}
