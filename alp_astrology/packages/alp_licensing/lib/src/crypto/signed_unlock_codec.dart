import 'dart:convert';

import 'package:crypto/crypto.dart';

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

    final months = productCode.contains('12') ? 12 : 6;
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

/// Creates and verifies `ALP1.<payload>.<signature>` unlock codes.
abstract final class SignedUnlockCodec {
  static String generateUnlockCode({
    required LicenseRequest request,
    required DateTime subscriptionStartsAt,
    String? signingSecret,
  }) {
    final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
    final start = subscriptionStartsAt.toUtc();
    final expiresAt = expiryFor(request, start);
    final token = SignedUnlockToken(
      version: request.version,
      productCode: request.productCode,
      email: request.email,
      subscriptionStartsAt: start,
      expiresAt: expiresAt,
    );
    return _encode(token, secret);
  }

  static SignedUnlockToken verifyUnlockCode(
    String unlockCode, {
    String? signingSecret,
    DateTime? now,
  }) {
    final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
    final token = decodeUnlockCode(
      unlockCode,
      signingSecret: secret,
    );
    final clock = now ?? DateTime.now().toUtc();
    if (!token.expiresAt.isAfter(clock)) {
      throw const FormatException('Unlock code has expired.');
    }
    return token;
  }

  /// Decodes and verifies signature without checking expiry.
  static SignedUnlockToken decodeUnlockCode(
    String unlockCode, {
    String? signingSecret,
  }) {
    final secret = signingSecret ?? AlpLicenseSigning.signingSecret;
    final trimmed = unlockCode.trim();
    final parts = trimmed.split('.');
    if (parts.length != 3 || parts[0] != AlpLicenseSigning.tokenPrefix) {
      throw const FormatException('Invalid unlock code format.');
    }

    final payloadPart = parts[1];
    final signaturePart = parts[2];
    final expectedSignature = _sign(payloadPart, secret);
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

  static DateTime expiryFor(LicenseRequest request, DateTime subscriptionStartsAt) {
    final utc = subscriptionStartsAt.toUtc();
    if (request.isLifetimePlan) {
      // Practical "lifetime" — far-future expiry (offline apps need a date).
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

  static String _encode(SignedUnlockToken token, String signingSecret) {
    final payloadBytes = utf8.encode(jsonEncode(token.toPayloadJson()));
    final payloadPart = base64Url.encode(payloadBytes).replaceAll('=', '');
    final signaturePart = _sign(payloadPart, signingSecret);
    return '${AlpLicenseSigning.tokenPrefix}.$payloadPart.$signaturePart';
  }

  static List<int> _decodeBase64Url(String value) {
    final normalized = value.padRight(
      value.length + ((4 - value.length % 4) % 4),
      '=',
    );
    return base64Url.decode(normalized);
  }

  static String _sign(String payloadPart, String signingSecret) {
    final digest = Hmac(sha256, utf8.encode(signingSecret)).convert(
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
