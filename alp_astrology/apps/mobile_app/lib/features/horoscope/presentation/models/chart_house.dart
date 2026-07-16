import 'chart_planet.dart';

/// A fixed rasi box in the South Indian chart grid.
class ChartHouse {
  /// Creates [ChartHouse].
  const ChartHouse({
    required this.signNumber,
    required this.signName,
    required this.gridRow,
    required this.gridCol,
    required this.planets,
    this.isLagnaHouse = false,
    this.bhavaNumber,
    this.highlightRed = false,
    this.highlightBlue = false,
    this.highlightSoonya = false,
  });

  /// Sign number (1–12).
  final int signNumber;

  /// Sign name (Mesha, Vrishabha, …).
  final String signName;

  /// Grid row (0–3).
  final int gridRow;

  /// Grid column (0–3).
  final int gridCol;

  /// Planets and markers in this sign.
  final List<ChartPlanet> planets;

  /// Whether lagna falls in this sign.
  final bool isLagnaHouse;

  /// Bhava number (1–12 from ALP sign), shown bottom-right when set.
  final int? bhavaNumber;

  /// Rule4/5 — red fill on highlighted sign boxes.
  final bool highlightRed;

  /// Light blue fill for ALP's Navamsa (D9) sign on the Rasi chart.
  final bool highlightBlue;

  /// Rasi chart — grey fill (`#B0B0B0`) for birth-tithi soonya signs.
  final bool highlightSoonya;
}
