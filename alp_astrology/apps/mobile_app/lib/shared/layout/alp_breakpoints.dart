/// Width breakpoints for mobile-first responsive layouts.
abstract final class AlpBreakpoints {
  static const double w320 = 320;
  static const double w360 = 360;
  static const double w375 = 375;
  static const double w390 = 390;
  static const double w412 = 412;
  static const double w480 = 480;
  static const double tablet = 600;
  static const double largeTablet = 900;

  /// Home menu / card grids: 2 → 3 → 4 columns.
  static int gridColumnCount(double width) {
    if (width >= largeTablet) {
      return 4;
    }
    if (width >= tablet) {
      return 3;
    }
    return 2;
  }

  static bool isCompactPhone(double width) => width < w360;

  static bool isTablet(double width) => width >= tablet;

  static bool isLargeTablet(double width) => width >= largeTablet;

  /// Wide enough for dense data tables instead of stacked cards.
  static bool useTableLayout(double width) => width >= tablet;
}
