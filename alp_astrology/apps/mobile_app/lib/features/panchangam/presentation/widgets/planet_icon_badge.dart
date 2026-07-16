import 'package:flutter/material.dart';

/// Visual identity for each graha in Panchangam lists.
abstract final class PlanetIconBadge {
  static const double size = 40;

  static ({IconData icon, Color foreground, Color background}) specFor(
    String planetName,
  ) {
    switch (planetName) {
      case 'Sun':
        return (
          icon: Icons.wb_sunny_rounded,
          foreground: const Color(0xFFE65100),
          background: const Color(0xFFFFF3E0),
        );
      case 'Moon':
        return (
          icon: Icons.brightness_2_rounded,
          foreground: const Color(0xFF3949AB),
          background: const Color(0xFFE8EAF6),
        );
      case 'Mars':
        return (
          icon: Icons.local_fire_department_rounded,
          foreground: const Color(0xFFC62828),
          background: const Color(0xFFFFEBEE),
        );
      case 'Mercury':
        return (
          icon: Icons.bolt_rounded,
          foreground: const Color(0xFF2E7D32),
          background: const Color(0xFFE8F5E9),
        );
      case 'Jupiter':
        return (
          icon: Icons.star_rounded,
          foreground: const Color(0xFFF57F17),
          background: const Color(0xFFFFFDE7),
        );
      case 'Venus':
        return (
          icon: Icons.favorite_rounded,
          foreground: const Color(0xFFAD1457),
          background: const Color(0xFFFCE4EC),
        );
      case 'Saturn':
        return (
          icon: Icons.donut_large_rounded,
          foreground: const Color(0xFF37474F),
          background: const Color(0xFFECEFF1),
        );
      case 'Rahu':
        return (
          icon: Icons.blur_on_rounded,
          foreground: const Color(0xFF424242),
          background: const Color(0xFFEEEEEE),
        );
      case 'Ketu':
        return (
          icon: Icons.link_off_rounded,
          foreground: const Color(0xFF6A1B9A),
          background: const Color(0xFFF3E5F5),
        );
      case 'Lagna':
        return (
          icon: Icons.flag_rounded,
          foreground: const Color(0xFF1565C0),
          background: const Color(0xFFE3F2FD),
        );
      default:
        return (
          icon: Icons.circle_outlined,
          foreground: const Color(0xFF616161),
          background: const Color(0xFFF5F5F5),
        );
    }
  }

  /// Circular graha icon used before planet names in lists.
  static Widget build(String planetName, {double dimension = size}) {
    final spec = specFor(planetName);

    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: spec.background,
        shape: BoxShape.circle,
        border: Border.all(
          color: spec.foreground.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: spec.foreground.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        spec.icon,
        size: dimension * 0.52,
        color: spec.foreground,
      ),
    );
  }
}
