import 'package:flutter/material.dart';

import '../assets/alp_assets.dart';

/// Faint ALP logo watermark for cream premium screens (Home, Clients, …).
class AlpScreenWatermark extends StatelessWidget {
  const AlpScreenWatermark({
    this.alignment = const Alignment(0, -0.35),
    super.key,
  });

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width * 0.88;

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Opacity(
          opacity: 0.055,
          child: SizedBox(
            width: size,
            height: size,
            child: AlpLogoImage(width: size, height: size),
          ),
        ),
      ),
    );
  }
}
