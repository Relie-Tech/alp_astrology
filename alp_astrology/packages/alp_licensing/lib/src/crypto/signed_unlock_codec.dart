import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

import '../models/license_request.dart';
import 'alp_license_signing.dart';

/// Signed offline unlock token exchanged between admin and user.
class SignedUnlockToken {
  const SignedUnlockToken({
    required this.version,
    required this.productCode,
    required this.email,
    required this.subscriptionStartsAt,
    required this.expiresAt,
  });

  final String version;
  final String productCode;
  final String email;
  final DateTime subscriptionStartsAt;
  final DateTime expiresAt;

  Map<String, dynamic> toPayloadJson() {
    return {
      'v': version,
      'p': productCode,
      'e': email,
      's': subscriptionStartsAt.toUtc().millisecondsSinceEpoch,
      'x': expiresAt.toUtc().millisecondsSinceEpoch,
    };
  }

  factory SignedUnlockToken.fromPayloadJson(Map<String, dynamic> json) {
    final expiresMs = json['x'];
    if (expiresMs is! int) {
      throw const FormatException('Unlock token expiry is missing.');
    }

    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresMs, isUtc: true);
    final productCode = '${json['p']}';
    final startMs = json['s'];
    final subscriptionStartsAt = startMs is int
        ? DateTime.fromMillisecondsSinceEpoch(startMs, isUtc: true)
        : _deriveSubscriptionStart(expiresAt, productCode);

    return SignedUnlockToken(
      version: '${json['v']}',
      productCode: productCode,
      email: '${json['e']}'.toLowerCase(),
      subscriptionStartsAt: subscriptionStartsAt,
      expiresAt: expiresAt,
    );
  }

  LicenseRequest toLicenseRequest() {
    return LicenseRequest(
      version: version,
      productCode: productCode,
      email: email,
    );
  }

  static DateTime _deriveSubscriptionStart(
    DateTime expiresAt,
    String productCode,
  ) {
    final utc = expiresAt.toUtc();
    if (productCode.toUpperCase().contains('LIFE')) {
      return utc;
    }
    final dayMatch = RegExp(r'(\d+)\s*DAY', caseSensitive: false)
        .firstMatch(productCode);
    if (dayMatch != null) {
      final days = int.parse(dayMatch.group(1)!);
      return utc.subtract(Duration(days: days));
    }

    final upper = productCode.toUpperCase();
    final months = upper.contains('TBSC') || upper.contains('TRN3')
        ? 3
        : (productCode.contains('12') ? 12 : 6);
    return DateTime.utc(
      utc.year,
      utc.month - months,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second,
      utc.millisecond,
      utc.microsecond,
    );
  }
}

/// Creates and verifies asymmetric (`ALP2.<payload>.<ed25519_signature>`) and
/// legacy (`ALP1.<payload>.<hmac_signature>`) unlock codes.
abstract final class SignedUnlockCodec {
  static final _ed25519 = Ed25519();

  /// Generates a signed unlock token. Defaults to asymmetric Ed25519 (`ALP2`).
  static Future<String> generateUnlockCode({
    required LicenseRequest request,
    required DateTime subscriptionStartsAt,
    String? privateKeySeed,
    String? signingSecret,
    bool useAsymmetric = true,
  }) async {
    final start = subscriptionStartsAt.toUtc();
    final expiresAt = expiryFor(request, start);
    final token = SignedUnlockToken(
      version: request.version,
      productCode: request.productCode,
      email: request.email,
      subscriptionStartsAt: start,
      expiresAt: expiresAt,
    );

    if (useAsymmetric) {
      final seed = privateKeySeed ?? AlpLicenseSigning.privateKeySeed;
      return _encodeEd25519(token, seed);
    } else {
      final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
      return _encodeHmac(token, secret);
    }
  }

  /// Synchronously generates legacy HMAC token (`ALP1`).
  static String generateUnlockCodeSync({
    required LicenseRequest request,
    required DateTime subscriptionStartsAt,
    String? signingSecret,
  }) {
    final start = subscriptionStartsAt.toUtc();
    final expiresAt = expiryFor(request, start);
    final token = SignedUnlockToken(
      version: request.version,
      productCode: request.productCode,
      email: request.email,
      subscriptionStartsAt: start,
      expiresAt: expiresAt,
    );
    final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
    return _encodeHmac(token, secret);
  }

  /// Verifies unlock code signature and confirms it has not expired.
  /// Supports both `ALP2` (Ed25519) and `ALP1` (HMAC).
  static Future<SignedUnlockToken> verifyUnlockCode(
    String unlockCode, {
    String? publicKeyBase64,
    String? signingSecret,
    DateTime? now,
  }) async {
    final token = await decodeUnlockCode(
      unlockCode,
      publicKeyBase64: publicKeyBase64,
      signingSecret: signingSecret,
    );
    final clock = now ?? DateTime.now().toUtc();
    if (!token.expiresAt.isAfter(clock)) {
      throw const FormatException('Unlock code has expired.');
    }
    return token;
  }

  /// Synchronously verifies a legacy `ALP1` unlock code.
  static SignedUnlockToken verifyUnlockCodeSync(
    String unlockCode, {
    String? signingSecret,
    DateTime? now,
  }) {
    final token = decodeUnlockCodeSync(
      unlockCode,
      signingSecret: signingSecret,
    );
    final clock = now ?? DateTime.now().toUtc();
    if (!token.expiresAt.isAfter(clock)) {
      throw const FormatException('Unlock code has expired.');
    }
    return token;
  }

  /// Decodes and verifies signature without checking expiry.
  static Future<SignedUnlockToken> decodeUnlockCode(
    String unlockCode, {
    String? publicKeyBase64,
    String? signingSecret,
  }) async {
    final trimmed = unlockCode.trim();
    final parts = trimmed.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid unlock code format.');
    }

    final prefix = parts[0];
    final payloadPart = parts[1];
    final signaturePart = parts[2];

    if (prefix == AlpLicenseSigning.tokenPrefixV2) {
      final pubKeyStr = publicKeyBase64 ?? AlpLicenseSigning.publicKeyBase64;
      final isValid = await _verifyEd25519(
        payloadPart: payloadPart,
        signaturePart: signaturePart,
        publicKeyBase64: pubKeyStr,
      );
      if (!isValid) {
        throw const FormatException('Unlock code signature is invalid.');
      }
    } else if (prefix == AlpLicenseSigning.tokenPrefixV1) {
      final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
      final expectedSignature = _signHmac(payloadPart, secret);
      if (!_constantTimeEquals(signaturePart, expectedSignature)) {
        throw const FormatException('Unlock code signature is invalid.');
      }
    } else {
      throw const FormatException('Invalid unlock code format.');
    }

    final payloadJson = jsonDecode(
      utf8.decode(_decodeBase64Url(payloadPart)),
    );
    if (payloadJson is! Map<String, dynamic>) {
      throw const FormatException('Unlock code payload is invalid.');
    }

    return SignedUnlockToken.fromPayloadJson(payloadJson);
  }

  /// Synchronously decodes and verifies a legacy `ALP1` unlock code.
  static SignedUnlockToken decodeUnlockCodeSync(
    String unlockCode, {
    String? signingSecret,
  }) {
    final trimmed = unlockCode.trim();
    final parts = trimmed.split('.');
    if (parts.length != 3 || parts[0] != AlpLicenseSigning.tokenPrefixV1) {
      throw const FormatException('Invalid unlock code format.');
    }

    final payloadPart = parts[1];
    final signaturePart = parts[2];
    final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
    final expectedSignature = _signHmac(payloadPart, secret);
    if (!_constantTimeEquals(signaturePart, expectedSignature)) {
      throw const FormatException('Unlock code signature is invalid.');
    }

    final payloadJson = jsonDecode(
      utf8.decode(_decodeBase64Url(payloadPart)),
    );
    if (payloadJson is! Map<String, dynamic>) {
      throw const FormatException('Unlock code payload is invalid.');
    }

    return SignedUnlockToken.fromPayloadJson(payloadJson);
  }

  /// Decodes payload JSON without validating signature (e.g. for inspection).
  static SignedUnlockToken decodePayload(String unlockCode) {
    final trimmed = unlockCode.trim();
    final parts = trimmed.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid unlock code format.');
    }

    final payloadJson = jsonDecode(
      utf8.decode(_decodeBase64Url(parts[1])),
    );
    if (payloadJson is! Map<String, dynamic>) {
      throw const FormatException('Unlock code payload is invalid.');
    }

    return SignedUnlockToken.fromPayloadJson(payloadJson);
  }

  static DateTime expiryFor(LicenseRequest request, DateTime subscriptionStartsAt) {
    final utc = subscriptionStartsAt.toUtc();
    if (request.isLifetimePlan) {
      return DateTime.utc(2099, 12, 31, 23, 59, 59);
    }
    final days = request.planDays;
    if (days != null) {
      return utc.add(Duration(days: days));
    }
    return DateTime.utc(
      utc.year,
      utc.month + request.planMonths,
      utc.day,
      utc.hour,
      utc.minute,
      utc.second,
      utc.millisecond,
      utc.microsecond,
    );
  }

  // --- Internal helpers ---

  static Future<String> _encodeEd25519(
    SignedUnlockToken token,
    String privateKeySeed,
  ) async {
    final payloadBytes = utf8.encode(jsonEncode(token.toPayloadJson()));
    final payloadPart = base64Url.encode(payloadBytes).replaceAll('=', '');

    List<int> seedBytes = utf8.encode(privateKeySeed);
    if (seedBytes.length != 32) {
      seedBytes = crypto.sha256.convert(seedBytes).bytes;
    }

    final keyPair = await _ed25519.newKeyPairFromSeed(seedBytes);
    final signature = await _ed25519.sign(
      utf8.encode(payloadPart),
      keyPair: keyPair,
    );
    final signaturePart = base64Url.encode(signature.bytes).replaceAll('=', '');
    return '${AlpLicenseSigning.tokenPrefixV2}.$payloadPart.$signaturePart';
  }

  static Future<bool> _verifyEd25519({
    required String payloadPart,
    required String signaturePart,
    required String publicKeyBase64,
  }) async {
    try {
      final pubKeyBytes = _decodeBase64Url(publicKeyBase64);
      final sigBytes = _decodeBase64Url(signaturePart);
      final publicKey = SimplePublicKey(pubKeyBytes, type: KeyPairType.ed25519);

      return await _ed25519.verify(
        utf8.encode(payloadPart),
        signature: Signature(sigBytes, publicKey: publicKey),
      );
    } catch (_) {
      return false;
    }
  }

  static String _encodeHmac(SignedUnlockToken token, String signingSecret) {
    final payloadBytes = utf8.encode(jsonEncode(token.toPayloadJson()));
    final payloadPart = base64Url.encode(payloadBytes).replaceAll('=', '');
    final signaturePart = _signHmac(payloadPart, signingSecret);
    return '${AlpLicenseSigning.tokenPrefixV1}.$payloadPart.$signaturePart';
  }

  static List<int> _decodeBase64Url(String value) {
    final normalized = value.padRight(
      value.length + ((4 - value.length % 4) % 4),
      '=',
    );
    return base64Url.decode(normalized);
  }

  static String _signHmac(String payloadPart, String signingSecret) {
    final digest = crypto.Hmac(crypto.sha256, utf8.encode(signingSecret)).convert(
      utf8.encode(payloadPart),
    );
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
