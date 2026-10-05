import 'package:flutter/material.dart';

/// Standard responsive breakpoints for ALP Astrology Web, Desktop, Tablet, and Mobile.
/// Follows specifications laid out in ALP_WEB_SAAS_SPECIFICATION.md.
class AlpBreakpoints {
  const AlpBreakpoints._();

  /// Handset devices (smartphones, small foldables): < 768px
  static const double mobileMax = 767.0;

  /// Tablet devices (iPads, Android tablets in portrait/landscape): 768px - 1023px
  static const double tabletMin = 768.0;
  static const double tabletMax = 1023.0;

  /// Standard Laptops (MacBook Air/Pro 13"-15", 1080p laptops): 1024px - 1439px
  static const double laptopMin = 1024.0;
  static const double laptopMax = 1439.0;

  /// Ultra-wide and Desktop Studio Monitors (1440p, 4K): >= 1440px
  static const double desktopMin = 1440.0;

  /// Max content boundary for ultra-wide displays to maintain ergonomic line-lengths
  static const double maxContentWidth = 1680.0;
}

/// Extension methods on [BuildContext] for ergonomic responsive checks.
extension AlpResponsiveContext on BuildContext {
  /// Screen size shortcuts
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Viewport classification
  bool get isMobile => screenWidth <= AlpBreakpoints.mobileMax;
  bool get isTablet =>
      screenWidth >= AlpBreakpoints.tabletMin &&
      screenWidth <= AlpBreakpoints.tabletMax;
  bool get isLaptop =>
      screenWidth >= AlpBreakpoints.laptopMin &&
      screenWidth <= AlpBreakpoints.laptopMax;
  bool get isDesktop => screenWidth >= AlpBreakpoints.desktopMin;

  /// Compound helpers
  bool get isTabletOrLarger => screenWidth >= AlpBreakpoints.tabletMin;
  bool get isWideScreen => screenWidth >= AlpBreakpoints.laptopMin; // Laptop or Desktop
}

/// A responsive widget builder that provides tailored layouts per breakpoint.
class AlpResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context) mobile;
  final Widget Function(BuildContext context)? tablet;
  final Widget Function(BuildContext context)? laptop;
  final Widget Function(BuildContext context)? desktop;

  const AlpResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.laptop,
    this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width >= AlpBreakpoints.desktopMin && desktop != null) {
          return desktop!(context);
        }

        if (width >= AlpBreakpoints.laptopMin && laptop != null) {
          return laptop!(context);
        }

        if (width >= AlpBreakpoints.tabletMin && tablet != null) {
          return tablet!(context);
        }

        return mobile(context);
      },
    );
  }
}

/// Wraps content in a horizontally centered container with a maximum width ceiling,
/// preventing extreme stretching on ultra-wide desktop monitors.
class AlpResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const AlpResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AlpBreakpoints.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}
