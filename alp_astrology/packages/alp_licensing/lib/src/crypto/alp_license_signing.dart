/// Cryptographic signing and verification material for offline unlock tokens.
///
/// Security Architecture:
/// - Tokens are signed asymmetrically using Ed25519 (`ALP2.<payload>.<signature>`).
/// - The private key seed is used ONLY by the Admin portal or backend licensing server to issue unlock codes.
/// - The client app (mobile/web) ONLY holds the public key to verify signatures.
/// - Even if an attacker decompiles the client app, they only get the public key,
///   making it impossible to forge unlock tokens.
/// - Legacy HMAC-SHA256 (`ALP1.<payload>.<signature>`) is maintained for backwards compatibility.
abstract final class AlpLicenseSigning {
  static const String tokenPrefixV1 = 'ALP1'; // Legacy HMAC
  static const String tokenPrefixV2 = 'ALP2'; // Modern Ed25519 Asymmetric

  /// Active default token prefix
  static const String tokenPrefix = tokenPrefixV2;

  // --- Asymmetric Ed25519 Keys ---

  /// Default 32-byte seed for deterministic local development and automated testing.
  static const String _defaultDevEd25519Seed =
      'ALP-DEV-ED25519-SEED-32BYTES-KEY';

  /// Asymmetric Ed25519 Private Key Seed (used by server/admin tool to sign tokens).
  /// In release builds, supply via `--dart-define=ALP_LICENSE_PRIVATE_KEY_SEED=...`.
  /// This must NEVER be embedded in release client apps.
  static const String privateKeySeed = String.fromEnvironment(
    'ALP_LICENSE_PRIVATE_KEY_SEED',
    defaultValue: _defaultDevEd25519Seed,
  );

  /// Default public key corresponding to `_defaultDevEd25519Seed`.
  static const String _defaultDevEd25519PublicKey =
      'j8idz2-2R1MFJKOCPGIAMCUTYitwjj9NbUpljJ-qOVM=';

  /// Asymmetric Ed25519 Public Key (base64Url encoded).
  /// Safe to embed in public client applications for offline signature verification.
  static const String publicKeyBase64 = String.fromEnvironment(
    'ALP_LICENSE_PUBLIC_KEY',
    defaultValue: _defaultDevEd25519PublicKey,
  );

  // --- Legacy HMAC Signing Material ---

  static const String _defaultSigningSecret =
      'ALP-DEV-SIGNING-KEY-CHANGE-BEFORE-PRODUCTION-v1';

  /// HMAC signing secret — kept for legacy `ALP1` backward compatibility.
  static const String signingSecret = String.fromEnvironment(
    'ALP_LICENSE_SIGNING_SECRET',
    defaultValue: _defaultSigningSecret,
  );
}
