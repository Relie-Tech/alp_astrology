/// Contract for producing stable device fingerprint used in offline licensing.
abstract class DeviceFingerprintProvider {
  /// Generates device fingerprint string for current device.
  Future<String> getDeviceFingerprint();
}

