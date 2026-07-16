import 'chart_house.dart';

/// Rasi or Navamsa chart data for [SouthIndianChartWidget].
enum ChartType {
  /// Birth rasi chart (D1).
  rasi,

  /// Navamsa chart (D9).
  navamsa,
}

/// South Indian chart payload with 12 fixed sign houses.
class ChartData {
  /// Creates [ChartData].
  const ChartData({
    required this.type,
    required this.centerTitle,
    required this.houses,
    this.centerTitleGradient = false,
  });

  /// Chart kind.
  final ChartType type;

  /// Title shown in the centre (Rasi Chart / Navamsa Chart).
  final String centerTitle;

  /// When true, [centerTitle] uses the ju theme gradient.
  final bool centerTitleGradient;

  /// Twelve fixed-sign houses.
  final List<ChartHouse> houses;

  /// Resolves a house by grid coordinates.
  ChartHouse? houseAt(int row, int col) {
    for (final house in houses) {
      if (house.gridRow == row && house.gridCol == col) {
        return house;
      }
    }
    return null;
  }
}
