import 'package:alp_licensing/alp_licensing.dart';
import 'package:test/test.dart';

void main() {
  group('LicenseRequest', () {
    test('parses wire key', () {
      final request = LicenseRequest.parse('2.4.0::ADV6Apt:User@Example.com');
      expect(request.version, '2.4.0');
      expect(request.productCode, 'ADV6Apt');
      expect(request.email, 'user@example.com');
      expect(request.planMonths, 6);
      expect(request.wireKey, '2.4.0::ADV6Apt:user@example.com');
    });

    test('rejects malformed key', () {
      expect(
        () => LicenseRequest.parse('bad-key'),
        throwsFormatException,
      );
    });

    test('parses seven-day trial product code', () {
      final request = LicenseRequest.parse('2.4.0::ADV7Day:tester@alp.com');
      expect(request.productCode, 'ADV7Day');
      expect(request.isTrialPlan, isTrue);
      expect(request.planDays, 7);
      expect(request.planMonths, 0);
    });

    test('withLicenseDays rewrites ADV6Apt to ADV7Day', () {
      final request = LicenseRequest.parse('2.4.0::ADV6Apt:tester@alp.com');
      final dayPlan = request.withLicenseDays(7);
      expect(dayPlan.wireKey, '2.4.0::ADV7Day:tester@alp.com');
      expect(dayPlan.planDays, 7);
    });

    test('lifetime plan has far-future expiry', () {
      final request = LicenseRequest.parse('2.4.0::ADV6Apt:tester@alp.com')
          .withLifetimePlan();
      expect(request.productCode, 'ADVLife');
      expect(request.isLifetimePlan, isTrue);
      expect(request.planMonths, 0);
      expect(
        SignedUnlockCodec.expiryFor(
          request,
          DateTime.utc(2026, 6, 24, 10, 30),
        ),
        DateTime.utc(2099, 12, 31, 23, 59, 59),
      );
    });
  });

  group('SignedUnlockCodec (Ed25519 Asymmetric ALP2)', () {
    const requestKey = '2.4.0::ADV6Apt:tester@alp.com';
    final subscriptionStartsAt = DateTime.utc(2026, 6, 24, 10, 30);

    test('generates and verifies asymmetric Ed25519 unlock code', () async {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      expect(unlockCode.startsWith('ALP2.'), isTrue);

      final token = await SignedUnlockCodec.verifyUnlockCode(
        unlockCode,
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );
      expect(token.email, 'tester@alp.com');
      expect(token.productCode, 'ADV6Apt');
      expect(token.subscriptionStartsAt, subscriptionStartsAt);
      expect(token.expiresAt, DateTime.utc(2026, 12, 24, 10, 30));
    });

    test('reset keeps original expiry even when generated later', () async {
      final request = LicenseRequest.parse(requestKey);
      final originalStart = DateTime.utc(2026, 1, 10, 8, 0);
      final resetGeneratedAt = DateTime.utc(2026, 4, 15, 12, 0);

      final firstCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: originalStart,
      );
      final resetCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: originalStart,
      );

      final firstToken = await SignedUnlockCodec.verifyUnlockCode(
        firstCode,
        now: resetGeneratedAt,
      );
      final resetToken = await SignedUnlockCodec.verifyUnlockCode(
        resetCode,
        now: resetGeneratedAt,
      );

      expect(firstToken.expiresAt, DateTime.utc(2026, 7, 10, 8, 0));
      expect(resetToken.expiresAt, firstToken.expiresAt);
      expect(resetToken.subscriptionStartsAt, originalStart);
    });

    test('rejects tampered signature', () async {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );
      final tampered = unlockCode.replaceFirst('ALP2.', 'ALP1.');

      expect(
        () => SignedUnlockCodec.decodeUnlockCode(tampered),
        throwsFormatException,
      );
    });

    test('rejects expired unlock code on verify', () async {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      expect(
        () => SignedUnlockCodec.verifyUnlockCode(
          unlockCode,
          now: subscriptionStartsAt.add(const Duration(days: 200)),
        ),
        throwsFormatException,
      );
    });

    test('decode allows reading expired code for admin reset', () async {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final token = await SignedUnlockCodec.decodeUnlockCode(unlockCode);
      expect(token.subscriptionStartsAt, subscriptionStartsAt);
      expect(token.expiresAt, DateTime.utc(2026, 12, 24, 10, 30));
    });

    test('seven-day trial expires after seven days', () async {
      final request = LicenseRequest.parse('2.4.0::ADV7Day:tester@alp.com');
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final activeToken = await SignedUnlockCodec.verifyUnlockCode(
        unlockCode,
        now: subscriptionStartsAt.add(const Duration(days: 6, hours: 23)),
      );
      expect(activeToken.expiresAt, DateTime.utc(2026, 7, 1, 10, 30));

      expect(
        () => SignedUnlockCodec.verifyUnlockCode(
          unlockCode,
          now: subscriptionStartsAt.add(const Duration(days: 8)),
        ),
        throwsFormatException,
      );
    });

    test('custom day count from product code', () {
      final request = LicenseRequest.parse('2.4.0::ADV14Day:tester@alp.com');
      expect(request.planDays, 14);
      expect(
        SignedUnlockCodec.expiryFor(request, subscriptionStartsAt),
        DateTime.utc(2026, 7, 8, 10, 30),
      );
    });
  });

  group('SignedUnlockCodec (Legacy HMAC ALP1)', () {
    const requestKey = '2.4.0::ADV6Apt:tester@alp.com';
    final subscriptionStartsAt = DateTime.utc(2026, 6, 24, 10, 30);

    test('generates and verifies legacy HMAC sync unlock code', () {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = SignedUnlockCodec.generateUnlockCodeSync(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      expect(unlockCode.startsWith('ALP1.'), isTrue);

      final token = SignedUnlockCodec.verifyUnlockCodeSync(
        unlockCode,
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );
      expect(token.email, 'tester@alp.com');
      expect(token.productCode, 'ADV6Apt');
    });

    test('async verifyUnlockCode seamlessly accepts legacy ALP1 code', () async {
      final request = LicenseRequest.parse(requestKey);
      final unlockCode = SignedUnlockCodec.generateUnlockCodeSync(
        request: request,
        subscriptionStartsAt: subscriptionStartsAt,
      );

      final token = await SignedUnlockCodec.verifyUnlockCode(
        unlockCode,
        now: subscriptionStartsAt.add(const Duration(days: 1)),
      );
      expect(token.email, 'tester@alp.com');
      expect(token.productCode, 'ADV6Apt');
    });
  });
}
