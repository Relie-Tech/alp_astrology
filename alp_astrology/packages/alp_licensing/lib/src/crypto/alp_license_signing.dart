/// Shared signing material for offline unlock tokens.
///
/// Replace via `--dart-define=ALP_LICENSE_SIGNING_SECRET=...` on test/release
/// builds. Default dev secret unchanged for local development.
abstract final class AlpLicenseSigning {
  static const String _defaultSigningSecret =
      'ALP-DEV-SIGNING-KEY-CHANGE-BEFORE-PRODUCTION-v1';

  static const String tokenPrefix = 'ALP1';

  /// HMAC signing secret — override per build via dart-define.
  static String get signingSecret => String.fromEnvironment(
        'ALP_LICENSE_SIGNING_SECRET',
        defaultValue: _defaultSigningSecret,
      );
}
