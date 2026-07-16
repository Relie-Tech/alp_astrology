import 'rasi_house.dart';

/// Whole-sign Navamsa (D9) chart with 12 houses.
class NavamsaChart {
  /// Creates [NavamsaChart].
  const NavamsaChart({
    required this.houses,
    required this.lagnaHouseNumber,
  });

  /// Twelve chart houses.
  final List<RasiHouse> houses;

  /// House number where lagna is placed.
  final int lagnaHouseNumber;

  /// Text lines for each house placement.
  List<String> get houseLines {
    return houses
        .map((house) => 'House ${house.houseNumber}: ${house.occupantsLabel}')
        .toList(growable: false);
  }

  /// Multi-line text representation of the chart.
  String get textDisplay => houseLines.join('\n');
}
