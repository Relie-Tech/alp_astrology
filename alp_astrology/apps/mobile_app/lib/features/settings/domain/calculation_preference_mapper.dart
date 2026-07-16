import 'package:sweph/sweph.dart';

/// Maps Settings preference ids to Swiss Ephemeris calculation options.
abstract final class CalculationPreferenceMapper {
  /// Default matches legacy ALP app: Sripathi + True node.
  static const defaultBhavaStyleId = 'sripathi';
  static const defaultLunarNodeId = 'true';

  static HeavenlyBody rahuBodyFor(String lunarNodeId) {
    return lunarNodeId == 'mean'
        ? HeavenlyBody.SE_MEAN_NODE
        : HeavenlyBody.SE_TRUE_NODE;
  }

  static bool useTrueNode(String lunarNodeId) => lunarNodeId != 'mean';

  static Hsys houseSystemFor(String bhavaStyleId) {
    return switch (bhavaStyleId) {
      'equal_30' => Hsys.W,
      _ => Hsys.S,
    };
  }
}
