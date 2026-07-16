import 'package:flutter/material.dart';

import '../assets/alp_assets.dart';

/// Small faint ALP logo in the centre of a South Indian rasi chart.
class AlpChartCenterWatermark extends StatelessWidget {
  const AlpChartCenterWatermark({
    required this.size,
    this.opacity = 0.13,
    super.key,
  });

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    if (size <= 0) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: opacity,
          child: AlpLogoImage(
            width: size,
            height: size,
          ),
        ),
      ),
    );
  }
}
