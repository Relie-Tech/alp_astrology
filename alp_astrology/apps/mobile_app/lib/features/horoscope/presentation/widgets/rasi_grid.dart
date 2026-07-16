import 'package:flutter/material.dart';

import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import 'arp_indicator.dart';

/// South-Indian style 4×4 rasi grid with optional ARP cell highlight.
class RasiGrid extends StatelessWidget {
  const RasiGrid({
    required this.activeRasiName,
    this.cellLabels = defaultZodiacOrder,
    this.showArpIndicator = true,
    this.arpLabel = 'ARP',
    super.key,
  });

  /// Rasi that currently holds the Actively Running Planet indicator.
  final String? activeRasiName;

  /// Display order — defaults to Mesha…Meena (mapped onto SI grid).
  final List<String> cellLabels;

  final bool showArpIndicator;
  final String arpLabel;

  /// Classical South Indian layout positions (row, col) by rasi name.
  static const Map<String, (int, int)> southIndianSlots = {
    'Meena': (0, 0),
    'Mesha': (0, 1),
    'Vrishabha': (0, 2),
    'Mithuna': (0, 3),
    'Kumbha': (1, 0),
    'Karka': (1, 3),
    'Makara': (2, 0),
    'Simha': (2, 3),
    'Dhanu': (3, 0),
    'Vrischika': (3, 1),
    'Tula': (3, 2),
    'Kanya': (3, 3),
  };

  static const List<String> defaultZodiacOrder = [
    'Mesha',
    'Vrishabha',
    'Mithuna',
    'Karka',
    'Simha',
    'Kanya',
    'Tula',
    'Vrischika',
    'Dhanu',
    'Makara',
    'Kumbha',
    'Meena',
  ];

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AlpBrandColors.homeGoldBorder, width: 1.5),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellW = constraints.maxWidth / 4;
            final cellH = constraints.maxHeight / 4;

            return Stack(
              children: [
                for (final entry in southIndianSlots.entries)
                  Positioned(
                    left: entry.value.$2 * cellW,
                    top: entry.value.$1 * cellH,
                    width: cellW,
                    height: cellH,
                    child: _RasiCell(
                      rasiName: entry.key,
                      isActive: entry.key == activeRasiName,
                      showArpIndicator: showArpIndicator,
                      arpLabel: arpLabel,
                    ),
                  ),
                Positioned(
                  left: cellW,
                  top: cellH,
                  width: cellW * 2,
                  height: cellH * 2,
                  child: Center(
                    child: Text(
                      'ARP',
                      style: AlpTypography.forLanguage(isEnglish: true).copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AlpBrandColors.homeGold,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RasiCell extends StatelessWidget {
  const _RasiCell({
    required this.rasiName,
    required this.isActive,
    required this.showArpIndicator,
    required this.arpLabel,
  });

  final String rasiName;
  final bool isActive;
  final bool showArpIndicator;
  final String arpLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive
            ? AlpBrandColors.homeGoldLight.withValues(alpha: 0.22)
            : Colors.transparent,
        border: Border.all(
          color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              rasiName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AlpTypography.forLanguage(isEnglish: true).copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const Spacer(),
            if (isActive && showArpIndicator)
              Align(
                alignment: Alignment.bottomRight,
                child: ArpIndicator(label: arpLabel),
              ),
          ],
        ),
      ),
    );
  }
}
