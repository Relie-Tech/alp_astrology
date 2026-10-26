import 'package:flutter/material.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';

class TrainingExpiredView extends StatelessWidget {
  const TrainingExpiredView({
    super.key,
    required this.expiredAt,
    required this.isEnglish,
    required this.onReactivate,
  });

  final DateTime expiredAt;
  final bool isEnglish;
  final VoidCallback onReactivate;

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}-${local.month.toString().padLeft(2, '0')}-${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isEn = isEnglish;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFCA5A5)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_clock_rounded,
                  color: Color(0xFFDC2626),
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isEn ? '90-Day Period Concluded' : '90 நாட்கள் பயிற்சி காலம் முடிவடைந்தது',
                textAlign: TextAlign.center,
                style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isEn
                    ? 'Your 90-day training access expired on ${_formatDate(expiredAt)}. Please contact the administration if you need further guidance or renewal.'
                    : 'உங்கள் 90 நாட்கள் பயிற்சி அணுகல் காலம் ${_formatDate(expiredAt)} அன்றுடன் முடிவடைந்துவிட்டது. மேலும் தொடர்புக்கு நிர்வாகியை அணுகவும்.',
                textAlign: TextAlign.center,
                style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                  fontSize: 14,
                  height: 1.5,
                  color: AlpBrandColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: onReactivate,
                icon: const Icon(Icons.key_rounded, size: 18),
                label: Text(
                  isEn ? 'Enter New Access Key' : 'புதிய சாவியை உள்ளிடவும்',
                  style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7C3AED),
                  side: const BorderSide(color: Color(0xFF7C3AED)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
