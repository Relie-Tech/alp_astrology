import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/client.dart';

/// Expanded client panel shown when a list row is selected (desktop ALP style).
class ClientDetailExpansionCard extends StatelessWidget {
  const ClientDetailExpansionCard({
    required this.client,
    required this.isEnglish,
    required this.onLoadHoroscope,
    required this.onModifyData,
    required this.onDelete,
    required this.onSendEmail,
    this.deleteFromCloud = false,
    this.onDeleteFromCloudChanged,
    super.key,
  });

  final Client client;
  final bool isEnglish;
  final VoidCallback onLoadHoroscope;
  final VoidCallback onModifyData;
  final VoidCallback onDelete;
  final VoidCallback onSendEmail;
  final bool deleteFromCloud;
  final ValueChanged<bool?>? onDeleteFromCloudChanged;

  static final _dateFormat = DateFormat('d-M-yyyy');
  static final _timeFormat = DateFormat('H:m:s');

  @override
  Widget build(BuildContext context) {
    final labelFont = AlpTypography.forLanguage(isEnglish: isEnglish);
    final dob = client.dateOfBirth;
    final tob = client.timeOfBirth;
    final place = client.city.trim().isNotEmpty
        ? client.city.trim().toUpperCase()
        : (isEnglish ? 'NOT SET' : 'இல்லை');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: AlpBrandColors.homeCream.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailLine(
                      label: isEnglish ? 'Date of Birth' : 'பிறந்த தேதி',
                      value: dob == null ? '—' : _dateFormat.format(dob),
                      style: labelFont,
                    ),
                    const SizedBox(height: 6),
                    _DetailLine(
                      label: isEnglish ? 'Time of Birth' : 'பிறந்த நேரம்',
                      value: tob == null ? '—' : _timeFormat.format(tob),
                      style: labelFont,
                    ),
                    const SizedBox(height: 6),
                    _DetailLine(
                      label: isEnglish ? 'Place of Birth' : 'பிறந்த ஊர்',
                      value: place,
                      style: labelFont,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _ClientActionButton(
                label: isEnglish ? 'Send\nEmail' : 'மின்னஞ்சல்\nஅனுப்பு',
                onTap: onSendEmail,
                minHeight: 72,
                minWidth: 88,
              ),
            ],
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            value: deleteFromCloud,
            onChanged: onDeleteFromCloudChanged,
            contentPadding: EdgeInsets.zero,
            dense: true,
            visualDensity: VisualDensity.compact,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AlpBrandColors.homeGold,
            checkColor: Colors.white,
            side: BorderSide(
              color: AlpBrandColors.homeGold.withValues(alpha: 0.65),
              width: 1.5,
            ),
            title: Text(
              isEnglish ? 'Delete from Cloud' : 'Cloud-ல் இருந்து நீக்கு',
              style: labelFont.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _ClientActionButton(
                  label: isEnglish ? 'Load Horoscope' : 'ஜாதகம்',
                  onTap: onLoadHoroscope,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ClientActionButton(
                  label: isEnglish ? 'Modify Data' : 'திருத்து',
                  onTap: onModifyData,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ClientActionButton(
                  label: isEnglish ? 'Delete' : 'நீக்கு',
                  onTap: onDelete,
                  isDestructive: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: style.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AlpBrandColors.textPrimary,
          height: 1.25,
        ),
        children: [
          TextSpan(text: '$label: '),
          TextSpan(
            text: value,
            style: style.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClientActionButton extends StatelessWidget {
  const _ClientActionButton({
    required this.label,
    required this.onTap,
    this.minHeight = 40,
    this.minWidth = 0,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final double minHeight;
  final double minWidth;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            minWidth: minWidth,
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: isDestructive
                  ? null
                  : AlpBrandColors.homeGoldGradient,
              color: isDestructive ? Colors.white : null,
              borderRadius: BorderRadius.circular(8),
              border: isDestructive
                  ? Border.all(color: Colors.red.shade400, width: 1.2)
                  : Border.all(
                      color: AlpBrandColors.homeGold.withValues(alpha: 0.35),
                      width: 1,
                    ),
              boxShadow: isDestructive
                  ? null
                  : [
                      BoxShadow(
                        color: AlpBrandColors.homeGold.withValues(alpha: 0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.alpFont(TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isDestructive
                      ? Colors.red.shade700
                      : Colors.white,
                  height: 1.15,
                )),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
