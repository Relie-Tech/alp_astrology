import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/assets/alp_assets.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Founder profile and ALP method overview.
class InventorConceptPage extends StatelessWidget {
  const InventorConceptPage({super.key});

  static EdgeInsets pagePadding(BuildContext context) =>
      AlpResponsive.pagePadding(context).copyWith(top: 12);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: const AlpGradientAppBar(
        title: 'Inventor & Concept',
      ),
      body: AlpResponsiveScreen(
        top: false,
        child: ListView(
          padding: pagePadding(context),
          children: const [
          _FounderProfileCard(),
          SizedBox(height: 20),
          _AlpConceptSection(),
          SizedBox(height: 16),
          _AlpHighlightCard(),
          SizedBox(height: 20),
          _ResearchSection(),
          SizedBox(height: 20),
          _QualificationsSection(),
          SizedBox(height: 20),
          _ContactSection(),
          SizedBox(height: 24),
          _CopyrightFooter(),
        ],
        ),
      ),
    );
  }
}

class _FounderProfileCard extends StatelessWidget {
  const _FounderProfileCard();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 48),
          padding: const EdgeInsets.fromLTRB(20, 64, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                'Dr. S. Pothuvudaimoorthy',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 18,
                    color: AlpBrandColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Founder & Researcher',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AlpBrandColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFE4A8)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFE8A317),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Fondly called 'Akshaya Yogi' (Source of Bliss)",
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF7A5A12),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _LinkRow(label: 'www.jothidam.tv'),
              const SizedBox(height: 6),
              const _LinkRow(label: 'www.alpastrology.com'),
            ],
          ),
        ),
        const Positioned(
          top: 0,
          child: _FounderAvatar(),
        ),
      ],
    );
  }
}

class _FounderAvatar extends StatelessWidget {
  const _FounderAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 108,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AlpBrandColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AlpBrandColors.primary.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: AlpFounderImage(
            width: 102,
            height: 102,
            errorBuilder: (_, __, ___) => ColoredBox(
              color: const Color(0xFFF3F4F6),
              child: Center(
                child: Text(
                  'SP',
                  style: GoogleFonts.inter(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AlpBrandColors.primary,
      ),
    );
  }
}

class _AlpConceptSection extends StatelessWidget {
  const _AlpConceptSection();

  @override
  Widget build(BuildContext context) {
    final body = GoogleFonts.inter(
      fontSize: 14,
      height: 1.55,
      color: AlpBrandColors.textPrimary,
      fontWeight: FontWeight.w500,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.menu_book_outlined,
          title: 'The ALP Concept',
        ),
        const SizedBox(height: 12),
        Text(
          'In traditional astrology, a person is identified by the star at birth '
          'based on the constellation in which the moon was placed. The Akshaya '
          'Lagna Paddathi (ALP) method of astrology focuses on the movement of '
          'the Lagna (Ascendant).',
          style: body,
        ),
        const SizedBox(height: 12),
        Text(
          'The Lagna traverses one nakshatra pada in exactly 1 year, 1 month and '
          '10 days. For example, a person born on 17-10-1964 with the Lagna star '
          'Aslesha will have ALP pada calculations that reveal the subtle movement '
          'of life events with remarkable precision.',
          style: body,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(color: AlpBrandColors.primary, width: 4),
            ),
          ),
          child: Text(
            '"Just as the moon keeps moving from the first star Aswini to the last '
            'one Revathi, the Lagna also keeps moving."',
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.5,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'These subtle distinctions cannot be found by any other method of '
          'astrology except ALP. When the ALP star is reached, significant life '
          'events can be documented with exact timing — a level of accuracy that '
          'sets this method apart.',
          style: body,
        ),
      ],
    );
  }
}

class _AlpHighlightCard extends StatelessWidget {
  const _AlpHighlightCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AlpBrandColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AlpBrandColors.primary.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                'Akshaya Lagna Paddathi (ALP)',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'ALP is a research-based predictive system. By tracking the Lagna '
            'through each nakshatra pada, the method pinpoints when major life '
            'themes activate. Practitioners can verify past events and forecast '
            'future periods with a structured, repeatable approach rooted in '
            'classical principles and years of field research.',
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.55,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResearchSection extends StatelessWidget {
  const _ResearchSection();

  static const _items = [
    'KP System',
    'Prasna Marga',
    'Nadi',
    'Rishi',
    'Palm Reading',
    'Past Life Therapy',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.workspace_premium_outlined,
          title: 'Research & Expertise',
        ),
        const SizedBox(height: 10),
        Text(
          'Decades of study and practice across multiple astrological traditions:',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.5,
            color: AlpBrandColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        ..._items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 7),
                  decoration: const BoxDecoration(
                    color: AlpBrandColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QualificationsSection extends StatelessWidget {
  const _QualificationsSection();

  static const _items = [
    'B.A. degree in Tamil literature at Annamalai University.',
    'M.A. Degree in Tamil literature at Manonmaniam Sundaranar University.',
    'B.Ed course at Simra college.',
    'PhD in Manuscript at Tamil University, Thanjavur.',
    'Practising Astrology for more than fifteen years.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.school_outlined,
          title: 'Qualifications',
        ),
        const SizedBox(height: 12),
        ..._items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: AlpBrandColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeading(
          icon: Icons.location_on_outlined,
          title: 'Contact Information',
        ),
        const SizedBox(height: 12),
        const _ContactRow(
          icon: Icons.location_on_outlined,
          text:
              'Dr Radhakrishnan Road, Ponnavarayan kottai, Pattukottai post, '
              'Thanjavur District.',
        ),
        _ContactRow(
          icon: Icons.email_outlined,
          text: 'smoorthyjothidar@gmail.com',
        ),
        _ContactRow(
          icon: Icons.phone_outlined,
          text: '+91 99407 71415',
        ),
        _ContactRow(
          icon: Icons.phone_outlined,
          text: '+91 70101 85856',
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AlpBrandColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AlpBrandColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyrightFooter extends StatelessWidget {
  const _CopyrightFooter();

  @override
  Widget build(BuildContext context) {
    return Text(
      'ALP method of astrology is copyrighted by the author',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AlpBrandColors.textSecondary,
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AlpBrandColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AlpBrandColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AlpBrandColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
