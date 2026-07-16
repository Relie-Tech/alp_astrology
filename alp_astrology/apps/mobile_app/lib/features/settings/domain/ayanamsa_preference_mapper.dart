import 'package:sweph/sweph.dart';

/// Maps Settings preference ids to Swiss Ephemeris [SiderealMode] values.
abstract final class AyanamsaPreferenceMapper {
  /// Default preference id when none is stored.
  static const defaultPreferenceId = 'lahiri';

  /// Resolves [preferenceId] to a Swiss Ephemeris sidereal mode.
  static SiderealMode toSiderealMode(String preferenceId) {
    return switch (preferenceId) {
      'lahiri' => SiderealMode.SE_SIDM_LAHIRI,
      'chitra_paksha' => SiderealMode.SE_SIDM_TRUE_CITRA,
      'pushya_paksha' => SiderealMode.SE_SIDM_TRUE_PUSHYA,
      'revathi_paksha' => SiderealMode.SE_SIDM_TRUE_REVATI,
      'fagan' => SiderealMode.SE_SIDM_FAGAN_BRADLEY,
      'deluce' => SiderealMode.SE_SIDM_DELUCE,
      'raman' => SiderealMode.SE_SIDM_RAMAN,
      'ushashashi' => SiderealMode.SE_SIDM_USHASHASHI,
      'krishnamurthy' => SiderealMode.SE_SIDM_KRISHNAMURTI,
      'djwhal_khul' => SiderealMode.SE_SIDM_DJWHAL_KHUL,
      'yukteshwar' => SiderealMode.SE_SIDM_YUKTESHWAR,
      'jn_bhasin' => SiderealMode.SE_SIDM_JN_BHASIN,
      'hipparchos' => SiderealMode.SE_SIDM_HIPPARCHOS,
      'sassanian' => SiderealMode.SE_SIDM_SASSANIAN,
      'sayana' => SiderealMode.SE_SIDM_FAGAN_BRADLEY,
      'custom' => SiderealMode.SE_SIDM_LAHIRI,
      _ => SiderealMode.SE_SIDM_LAHIRI,
    };
  }

  /// Human-readable label for debug logs.
  static String labelFor(String preferenceId) {
    return switch (preferenceId) {
      'lahiri' => 'Lahiri (SE_SIDM_LAHIRI)',
      'chitra_paksha' => 'Chitra Paksha (SE_SIDM_TRUE_CITRA)',
      'pushya_paksha' => 'Pushya Paksha (SE_SIDM_TRUE_PUSHYA)',
      'revathi_paksha' => 'Revathi Paksha (SE_SIDM_TRUE_REVATI)',
      'fagan' => 'Fagan-Bradley (SE_SIDM_FAGAN_BRADLEY)',
      'deluce' => 'Deluce (SE_SIDM_DELUCE)',
      'raman' => 'Raman (SE_SIDM_RAMAN)',
      'ushashashi' => 'Ushashashi (SE_SIDM_USHASHASHI)',
      'krishnamurthy' => 'Krishnamurti (SE_SIDM_KRISHNAMURTI)',
      'djwhal_khul' => 'Djwhal Khul (SE_SIDM_DJWHAL_KHUL)',
      'yukteshwar' => 'Yukteshwar (SE_SIDM_YUKTESHWAR)',
      'jn_bhasin' => 'JN Bhasin (SE_SIDM_JN_BHASIN)',
      'hipparchos' => 'Hipparchos (SE_SIDM_HIPPARCHOS)',
      'sassanian' => 'Sassanian (SE_SIDM_SASSANIAN)',
      'sayana' => 'Sayana (tropical fallback SE_SIDM_FAGAN_BRADLEY)',
      'custom' => 'Custom (fallback SE_SIDM_LAHIRI)',
      _ => 'Unknown (fallback SE_SIDM_LAHIRI)',
    };
  }
}
