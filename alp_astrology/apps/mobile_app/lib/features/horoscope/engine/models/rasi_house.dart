/// A single house in a rasi (whole-sign) chart.
class RasiHouse {
  /// Creates [RasiHouse].
  const RasiHouse({
    required this.houseNumber,
    required this.signName,
    this.occupants = const <String>[],
  });

  /// House number (1-12).
  final int houseNumber;

  /// Sign occupying this house.
  final String signName;

  /// Bodies placed in this house (for example, Lagna, Sun, Moon (R)).
  final List<String> occupants;

  /// Whether lagna is placed in this house.
  bool get hasLagna => occupants.contains('Lagna');

  /// Text label for house occupants.
  String get occupantsLabel {
    if (occupants.isEmpty) {
      return 'Empty';
    }
    return occupants.join(', ');
  }

  /// Creates a copy with additional [occupants].
  RasiHouse withOccupants(List<String> occupants) {
    return RasiHouse(
      houseNumber: houseNumber,
      signName: signName,
      occupants: occupants,
    );
  }
}
