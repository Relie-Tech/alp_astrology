import 'package:alp_licensing/alp_licensing.dart';

import 'admin_license_history_store.dart';

enum UnlockGenerationMode {
  newSubscription,
  resetSubscription,
}

/// Admin override for the plan encoded into a new unlock code.
enum AdminLicensePlan {
  /// Keep product code from the pasted user key.
  fromKey,

  sixMonths,
  twelveMonths,

  /// Use [licenseDays] from the days field.
  customDays,

  lifetime,
}

class GeneratedUnlockResult {
  const GeneratedUnlockResult({
    required this.mode,
    required this.request,
    required this.unlockCode,
    required this.subscriptionStartsAt,
    required this.expiresAt,
  });

  final UnlockGenerationMode mode;
  final LicenseRequest request;
  final String unlockCode;
  final DateTime subscriptionStartsAt;
  final DateTime expiresAt;
}

class ParsedUnlockCode {
  const ParsedUnlockCode({
    required this.request,
    required this.subscriptionStartsAt,
    required this.expiresAt,
    required this.isExpired,
  });

  final LicenseRequest request;
  final DateTime subscriptionStartsAt;
  final DateTime expiresAt;
  final bool isExpired;
}

class ResolvedSubscriptionDates {
  const ResolvedSubscriptionDates({
    required this.subscriptionStartsAt,
    required this.expiresAt,
    required this.source,
  });

  final DateTime subscriptionStartsAt;
  final DateTime expiresAt;
  final String source;
}

class UnlockGeneratorService {
  UnlockGeneratorService(this._historyStore);

  final AdminLicenseHistoryStore _historyStore;

  static Future<UnlockGeneratorService> open() async {
    final store = await AdminLicenseHistoryStore.open();
    return UnlockGeneratorService(store);
  }

  List<AdminLicenseHistoryEntry> get recentHistory => _historyStore.allEntries;

  Future<GeneratedUnlockResult> generateNew(
    String requestKey, {
    AdminLicensePlan plan = AdminLicensePlan.lifetime,
    int? licenseDays,
  }) async {
    final rawRequest = LicenseRequest.parse(requestKey);
    // Basic astrology software (ALPASBasic) is exclusively a Lifetime license.
    final request = rawRequest.productCode.toUpperCase().startsWith('ALPASBASIC') || plan == AdminLicensePlan.lifetime
        ? rawRequest.withLifetimePlan()
        : switch (plan) {
            AdminLicensePlan.fromKey => rawRequest,
            AdminLicensePlan.sixMonths => rawRequest.withMonthPlan(6),
            AdminLicensePlan.twelveMonths => rawRequest.withMonthPlan(12),
            AdminLicensePlan.customDays => rawRequest.withLicenseDays(licenseDays ?? 7),
            AdminLicensePlan.lifetime => rawRequest.withLifetimePlan(),
          };
    final subscriptionStartsAt = DateTime.now().toUtc();
    final result = await _build(
      mode: UnlockGenerationMode.newSubscription,
      request: request,
      subscriptionStartsAt: subscriptionStartsAt,
    );

    await _historyStore.save(
      AdminLicenseHistoryEntry(
        email: request.email,
        productCode: request.productCode,
        requestKey: request.wireKey,
        subscriptionStartsAt: result.subscriptionStartsAt,
        expiresAt: result.expiresAt,
        savedAt: DateTime.now().toUtc(),
      ),
    );

    return result;
  }

  /// Generates a training lessons license key for a student.
  /// Accepts either a full wire request key (e.g. `3.4.0::ALP3TBsc3:veettusamayalhub@gmail.com`)
  /// or a plain email address.
  Future<GeneratedUnlockResult> generateTrainingKey({
    required String requestOrEmail,
    int? days,
    String defaultProductCode = 'ALP3TBsc3',
    String defaultVersion = '3.4.0',
  }) async {
    final trimmed = requestOrEmail.trim();
    LicenseRequest request;
    if (trimmed.contains('::')) {
      request = LicenseRequest.parse(trimmed);
      if (days != null && days > 0 && days != 90) {
        request = request.withLicenseDays(days);
      }
    } else {
      final cleanedEmail = trimmed.toLowerCase();
      if (!cleanedEmail.contains('@') || !cleanedEmail.contains('.')) {
        throw const FormatException('சரியான மின்னஞ்சல் (Email) அல்லது Request Key உள்ளிடவும்');
      }
      final productCode = (days != null && days > 0 && days != 90)
          ? 'TRN${days}Day'
          : defaultProductCode;
      request = LicenseRequest(
        version: defaultVersion,
        productCode: productCode,
        email: cleanedEmail,
      );
    }
    final subscriptionStartsAt = DateTime.now().toUtc();
    final result = await _build(
      mode: UnlockGenerationMode.newSubscription,
      request: request,
      subscriptionStartsAt: subscriptionStartsAt,
    );

    await _historyStore.save(
      AdminLicenseHistoryEntry(
        email: request.email,
        productCode: request.productCode,
        requestKey: request.wireKey,
        subscriptionStartsAt: result.subscriptionStartsAt,
        expiresAt: result.expiresAt,
        savedAt: DateTime.now().toUtc(),
      ),
    );

    return result;
  }

  Future<GeneratedUnlockResult> generateResetAuto({
    required String requestKey,
    String? oldUnlockCode,
  }) async {
    final dates = await resolveSubscriptionDates(
      requestKey: requestKey,
      oldUnlockCode: oldUnlockCode,
    );

    return await generateReset(
      requestKey: requestKey,
      subscriptionStartsAt: dates.subscriptionStartsAt,
    );
  }

  Future<ResolvedSubscriptionDates> resolveSubscriptionDates({
    required String requestKey,
    String? oldUnlockCode,
  }) async {
    final request = LicenseRequest.parse(requestKey);
    final trimmedOldCode = oldUnlockCode?.trim() ?? '';

    if (trimmedOldCode.isNotEmpty) {
      final parsed = parseExistingUnlockCode(trimmedOldCode);
      if (parsed.request.email != request.email ||
          parsed.request.productCode != request.productCode) {
        throw const FormatException(
          'Old unlock code does not match this user key.',
        );
      }
      return ResolvedSubscriptionDates(
        subscriptionStartsAt: parsed.subscriptionStartsAt,
        expiresAt: parsed.expiresAt,
        source: 'Old unlock code',
      );
    }

    final byKey = _historyStore.findByRequestKey(request.wireKey);
    if (byKey != null) {
      return ResolvedSubscriptionDates(
        subscriptionStartsAt: byKey.subscriptionStartsAt,
        expiresAt: byKey.expiresAt,
        source: 'Admin history',
      );
    }

    final byEmail = _historyStore.findByEmailAndProduct(
      email: request.email,
      productCode: request.productCode,
    );
    if (byEmail != null) {
      return ResolvedSubscriptionDates(
        subscriptionStartsAt: byEmail.subscriptionStartsAt,
        expiresAt: byEmail.expiresAt,
        source: 'Admin history',
      );
    }

    throw const FormatException(
      'Original start date not found. Paste the old unlock code from this user.',
    );
  }

  Future<GeneratedUnlockResult> generateReset({
    required String requestKey,
    required DateTime subscriptionStartsAt,
  }) async {
    final request = LicenseRequest.parse(requestKey);
    final start = subscriptionStartsAt.toUtc();
    final expiresAt = SignedUnlockCodec.expiryFor(request, start);
    final now = DateTime.now().toUtc();
    if (!expiresAt.isAfter(now)) {
      throw const FormatException(
        'Subscription period has already expired. Issue a new plan instead.',
      );
    }

    return _build(
      mode: UnlockGenerationMode.resetSubscription,
      request: request,
      subscriptionStartsAt: start,
    );
  }

  ParsedUnlockCode parseExistingUnlockCode(String unlockCode) {
    final token = SignedUnlockCodec.decodePayload(unlockCode);
    final now = DateTime.now().toUtc();
    return ParsedUnlockCode(
      request: token.toLicenseRequest(),
      subscriptionStartsAt: token.subscriptionStartsAt,
      expiresAt: token.expiresAt,
      isExpired: !token.expiresAt.isAfter(now),
    );
  }

  Future<GeneratedUnlockResult> _build({
    required UnlockGenerationMode mode,
    required LicenseRequest request,
    required DateTime subscriptionStartsAt,
  }) async {
    final unlockCode = await SignedUnlockCodec.generateUnlockCode(
      request: request,
      subscriptionStartsAt: subscriptionStartsAt,
    );
    final token = SignedUnlockCodec.decodePayload(unlockCode);

    return GeneratedUnlockResult(
      mode: mode,
      request: request,
      unlockCode: unlockCode,
      subscriptionStartsAt: token.subscriptionStartsAt,
      expiresAt: token.expiresAt,
    );
  }
}
