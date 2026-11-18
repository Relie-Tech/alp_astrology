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
  static const double laptop = 1024;
  static const double desktop = 1440;
  static const double maxStudioWidth = 1680;
  static const double desktopSidebar = 1200;

  /// Whether width is large enough for a persistent desktop sidebar (>= 1200px).
  /// Tablets (< 1200px) use full-width mode for optimal teaching and screen-sharing.
  static bool showDesktopSidebar(double width) => width >= desktopSidebar;

  /// Home menu / card grids: 2 → 3 → 4 columns.
  static int gridColumnCount(double width) {
    if (width >= desktop) {
      return 6;
    }
    if (width >= laptop) {
      return 5;
    }
    if (width >= largeTablet) {
      return 4;
    }
    if (width >= tablet) {
      return 3;
    }
    return 2;
  }

  static bool isCompactPhone(double width) => width < w360;

  static bool isTablet(double width) => width >= tablet && width < laptop;

  static bool isLargeTablet(double width) => width >= largeTablet;

  static bool isLaptop(double width) => width >= laptop && width < desktop;

  static bool isDesktop(double width) => width >= desktop;

  /// Wide enough for 2-column or 3-column split studio workspace (>= 1024px)
  static bool isWideStudio(double width) => width >= laptop;

  /// Wide enough for dense data tables instead of stacked cards.
  static bool useTableLayout(double width) => width >= tablet;
}

