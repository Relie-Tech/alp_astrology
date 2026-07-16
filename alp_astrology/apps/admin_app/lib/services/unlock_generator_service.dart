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

  Future<GeneratedUnlockResult> generateNew(
    String requestKey, {
    AdminLicensePlan plan = AdminLicensePlan.fromKey,
    int? licenseDays,
  }) async {
    var request = LicenseRequest.parse(requestKey);
    request = switch (plan) {
      AdminLicensePlan.fromKey => request,
      AdminLicensePlan.sixMonths => request.withMonthPlan(6),
      AdminLicensePlan.twelveMonths => request.withMonthPlan(12),
      AdminLicensePlan.customDays => request.withLicenseDays(
          licenseDays ??
              (throw const FormatException(
                'Enter a valid number of license days (e.g. 7)',
              )),
        ),
      AdminLicensePlan.lifetime => request.withLifetimePlan(),
    };
    final subscriptionStartsAt = DateTime.now().toUtc();
    final result = _build(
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

    return generateReset(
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

  GeneratedUnlockResult generateReset({
    required String requestKey,
    required DateTime subscriptionStartsAt,
  }) {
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
    final token = SignedUnlockCodec.decodeUnlockCode(unlockCode);
    final now = DateTime.now().toUtc();
    return ParsedUnlockCode(
      request: token.toLicenseRequest(),
      subscriptionStartsAt: token.subscriptionStartsAt,
      expiresAt: token.expiresAt,
      isExpired: !token.expiresAt.isAfter(now),
    );
  }

  GeneratedUnlockResult _build({
    required UnlockGenerationMode mode,
    required LicenseRequest request,
    required DateTime subscriptionStartsAt,
  }) {
    final unlockCode = SignedUnlockCodec.generateUnlockCode(
      request: request,
      subscriptionStartsAt: subscriptionStartsAt,
    );
    final token = SignedUnlockCodec.decodeUnlockCode(unlockCode);

    return GeneratedUnlockResult(
      mode: mode,
      request: request,
      unlockCode: unlockCode,
      subscriptionStartsAt: token.subscriptionStartsAt,
      expiresAt: token.expiresAt,
    );
  }
}
