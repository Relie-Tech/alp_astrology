/// Navamsa position for a graha or lagna.
class NavamsaPosition {
  /// Creates [NavamsaPosition].
  const NavamsaPosition({
    required this.bodyName,
    required this.signName,
    required this.signNumber,
  });

  /// Body label (for example, Sun, Moon, Lagna).
  final String bodyName;

  /// Navamsa sign name.
  final String signName;

  /// Navamsa sign number (1-12).
  final int signNumber;
}
