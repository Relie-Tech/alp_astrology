import 'package:flutter/material.dart';

import '../widgets/alp_form_widgets.dart';
import 'alp_breakpoints.dart';

/// Responsive layout helpers derived from [MediaQuery] and [LayoutBuilder].
abstract final class AlpResponsive {
  static Size screenSizeOf(BuildContext context) => MediaQuery.sizeOf(context);

  static double widthOf(BuildContext context) => screenSizeOf(context).width;

  static double heightOf(BuildContext context) => screenSizeOf(context).height;

  static EdgeInsets viewPaddingOf(BuildContext context) =>
      MediaQuery.viewPaddingOf(context);

  static EdgeInsets viewInsetsOf(BuildContext context) =>
      MediaQuery.viewInsetsOf(context);

  static bool isWideStudio(BuildContext context) =>
      AlpBreakpoints.isWideStudio(widthOf(context));

  static bool isLaptop(BuildContext context) =>
      AlpBreakpoints.isLaptop(widthOf(context));

  static bool isDesktop(BuildContext context) =>
      AlpBreakpoints.isDesktop(widthOf(context));

  /// Horizontal page padding that scales with viewport width.
  static double pageHorizontalPadding(BuildContext context) {
    final width = widthOf(context);
    if (width >= AlpBreakpoints.desktop) {
      return 48;
    }
    if (width >= AlpBreakpoints.laptop) {
      return 36;
    }
    if (width >= AlpBreakpoints.largeTablet) {
      return 32;
    }
    if (width >= AlpBreakpoints.tablet) {
      return 24;
    }
    if (width <= AlpBreakpoints.w320) {
      return 12;
    }
    return AlpFormLayout.pageH;
  }

  static EdgeInsets pagePadding(BuildContext context) {
    final horizontal = pageHorizontalPadding(context);
    return EdgeInsets.fromLTRB(
      horizontal,
      AlpFormLayout.fieldGap * 0.75,
      horizontal,
      AlpFormLayout.sectionGap,
    );
  }

  static double gridSpacing(BuildContext context) {
    final width = widthOf(context);
    if (width >= AlpBreakpoints.laptop) {
      return AlpFormLayout.fieldGap * 1.25;
    }
    if (width >= AlpBreakpoints.tablet) {
      return AlpFormLayout.fieldGap;
    }
    return AlpFormLayout.fieldGap * 0.875;
  }

  static int gridColumnCount(BuildContext context) =>
      AlpBreakpoints.gridColumnCount(widthOf(context));

  static int gridColumnCountForWidth(double width) =>
      AlpBreakpoints.gridColumnCount(width);

  /// Max content width on tablets / laptops / desktops (centred column).
  static double contentMaxWidth(BuildContext context) {
    final width = widthOf(context);
    if (width >= AlpBreakpoints.desktop) {
      return 1200;
    }
    if (width >= AlpBreakpoints.laptop) {
      return 1024;
    }
    if (width >= AlpBreakpoints.largeTablet) {
      return 960;
    }
    if (width >= AlpBreakpoints.tablet) {
      return 840;
    }
    return width;
  }

  /// Hero header aspect ratio (width / height).
  static double homeHeaderAspectRatio(BuildContext context) {
    final width = widthOf(context);
    if (width >= AlpBreakpoints.largeTablet) {
      return 2.8;
    }
    if (width >= AlpBreakpoints.tablet) {
      return 2.4;
    }
    if (width <= AlpBreakpoints.w320) {
      return 1.05;
    }
    return 1.12;
  }

  static double fractionOfWidth(BuildContext context, double fraction) =>
      widthOf(context) * fraction;

  static double fractionOfHeight(BuildContext context, double fraction) =>
      heightOf(context) * fraction;
}
