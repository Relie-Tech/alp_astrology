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

  /// Horizontal page padding that scales with viewport width.
  static double pageHorizontalPadding(BuildContext context) {
    final width = widthOf(context);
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
    if (width >= AlpBreakpoints.tablet) {
      return AlpFormLayout.fieldGap;
    }
    return AlpFormLayout.fieldGap * 0.875;
  }

  static int gridColumnCount(BuildContext context) =>
      AlpBreakpoints.gridColumnCount(widthOf(context));

  static int gridColumnCountForWidth(double width) =>
      AlpBreakpoints.gridColumnCount(width);

  /// Max content width on tablets / foldables (centred column).
  static double contentMaxWidth(BuildContext context) {
    final width = widthOf(context);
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
