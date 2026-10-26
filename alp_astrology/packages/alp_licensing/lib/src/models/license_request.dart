/// Parsed license request key from the mobile purchase screen.
///
/// Format: `{version}::{productCode}:{email}`
/// Example: `2.4.0::ADV6Apt:user@example.com`
class LicenseRequest {
  const LicenseRequest({
    required this.version,
    required this.productCode,
    required this.email,
  });

  final String version;
  final String productCode;
  final String email;

  /// Standard wire format shown in the app.
  String get wireKey => '$version::$productCode:$email';

  static final RegExp _dayPlanPattern = RegExp(
    r'(\d+)\s*DAY',
    caseSensitive: false,
  );

  /// Day-based plans such as `ADV7Day` / `Alp14Day`.
  int? get planDays {
    final match = _dayPlanPattern.firstMatch(productCode);
    if (match == null) {
      return null;
    }
    return int.parse(match.group(1)!);
  }

  /// Whether this product uses day-based expiry.
  bool get isDayPlan => planDays != null;

  /// Lifetime / no practical expiry (`ADVLife`, `A2Life`, …).
  bool get isLifetimePlan =>
      productCode.toUpperCase().contains('LIFE');

  /// Alias kept for older call sites / tests.
  bool get isTrialPlan => isDayPlan;

  /// Subscription length in months derived from [productCode].
  ///
  /// Day / lifetime plans return `0`.
  int get planMonths {
    if (isDayPlan || isLifetimePlan) {
      return 0;
    }
    final upper = productCode.toUpperCase();
    if (upper.contains('TBSC3') || upper.contains('TBSC') || upper.contains('TRN3')) {
      return 3;
    }
    if (productCode.contains('12')) {
      return 12;
    }
    if (productCode.contains('6')) {
      return 6;
    }
    return 6;
  }

  /// Whether this product is the ALP Training Lessons plan (e.g. `ALP3TBsc3`, `TRN90Day`).
  bool get isTrainingPlan =>
      productCode.toUpperCase().startsWith('TRN') ||
      productCode.toUpperCase().contains('TBSC');

  String get _tierPrefix {
    final upper = productCode.toUpperCase();
    if (upper.startsWith('ALP3TBSC')) {
      return 'ALP3TBsc';
    }
    if (upper.startsWith('TRN')) {
      return 'TRN';
    }
    if (upper.startsWith('A2')) {
      return 'A2';
    }
    // Compatibility: basic plan is generated as `ALPASBasic` in wire format.
    // Keep the prefix so admin-generated plan rewrites still start with `ALPASBasic`.
    if (upper.startsWith('ALPASBASIC')) {
      return 'ALPASBasic';
    }
    if (upper.startsWith('BAS')) {
      return 'BAS';
    }
    return 'ADV';
  }

  /// Rewrites product code to a day plan while keeping version + email.
  ///
  /// Example: `ADV6Apt` + 7 days → `ADV7Day`.
  LicenseRequest withLicenseDays(int days) {
    if (days <= 0) {
      throw ArgumentError.value(days, 'days', 'Must be greater than zero.');
    }
    return LicenseRequest(
      version: version,
      productCode: '$_tierPrefix${days}Day',
      email: email,
    );
  }

  /// Rewrites to a fixed month plan (`ADV6Apt` / `ADV12Apt`).
  LicenseRequest withMonthPlan(int months) {
    if (months != 6 && months != 12) {
      throw ArgumentError.value(months, 'months', 'Use 6 or 12.');
    }
    return LicenseRequest(
      version: version,
      productCode: '$_tierPrefix${months}Apt',
      email: email,
    );
  }

  /// Rewrites to lifetime plan (`ADVLife`).
  LicenseRequest withLifetimePlan() {
    return LicenseRequest(
      version: version,
      productCode: '${_tierPrefix}Life',
      email: email,
    );
  }

  /// Parses [value] or throws [FormatException].
  static LicenseRequest parse(String value) {
    final trimmed = value.trim();
    final parts = trimmed.split('::');
    if (parts.length != 2) {
      throw FormatException('Invalid license request key format.', trimmed);
    }

    final version = parts[0].trim();
    final tail = parts[1];
    final emailSeparator = tail.indexOf(':');
    if (emailSeparator <= 0 || emailSeparator >= tail.length - 1) {
      throw FormatException('Invalid license request key format.', trimmed);
    }

    final productCode = tail.substring(0, emailSeparator).trim();
    final email = tail.substring(emailSeparator + 1).trim().toLowerCase();
    if (version.isEmpty || productCode.isEmpty || email.isEmpty) {
      throw FormatException('Invalid license request key format.', trimmed);
    }
    if (!email.contains('@')) {
      throw FormatException('Invalid email in license request key.', trimmed);
    }

    return LicenseRequest(
      version: version,
      productCode: productCode,
      email: email,
    );
  }
}
