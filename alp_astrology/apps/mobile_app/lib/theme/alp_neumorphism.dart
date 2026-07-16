import 'package:flutter/material.dart';

/// Subtle neumorphic shadows for ALP home surfaces.
abstract final class AlpNeumorphism {
  /// Canvas behind neumorphic cards — slightly off-white.
  static const Color surface = Color(0xFFF2F3F7);

  /// Raised element on [surface] (menu cards).
  static List<BoxShadow> raised({Color? base}) {
    final bg = base ?? surface;
    return <BoxShadow>[
      BoxShadow(
        color: _darken(bg, 0.12),
        offset: const Offset(5, 5),
        blurRadius: 12,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: Colors.white.withValues(alpha: 0.92),
        offset: const Offset(-4, -4),
        blurRadius: 10,
        spreadRadius: 0,
      ),
    ];
  }

  /// Embossed white disc on gradient banner (logo holder).
  static List<BoxShadow> embossedDiscOnGradient = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.18),
      offset: const Offset(4, 5),
      blurRadius: 10,
    ),
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.85),
      offset: const Offset(-3, -3),
      blurRadius: 8,
    ),
  ];

  /// Soft icon well inside a neumorphic card.
  static List<BoxShadow> iconWell = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.06),
      offset: const Offset(2, 2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.9),
      offset: const Offset(-1, -1),
      blurRadius: 3,
      spreadRadius: -1,
    ),
  ];

  static Color _darken(Color color, double amount) {
    return Color.lerp(color, Colors.black, amount) ?? color;
  }
}
