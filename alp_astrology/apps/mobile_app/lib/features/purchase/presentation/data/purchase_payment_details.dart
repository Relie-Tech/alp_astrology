/// Bank and UPI details for ALP subscription payments.
abstract final class PurchasePaymentDetails {
  static const String accountName = 'Pothuvudaimoorthy';
  static const String accountNumber = '916010066703856';
  static const String bankName = 'Axis Bank';
  static const String ifscCode = 'UTIB0001124';
  static const String branch = 'Pattukkottai';
  static const String upiId = 'indianastrologermoorthy@okaxis';
  static const String paytmNumber = '+917010185656';
  static const String phonePrimary = '+919940771415';
  static const String phoneSecondary = '+917010185656';
  static const String licenseKeyVersion = '2.4.0';
}

enum PurchasePlan {
  sixMonths(
    months: 6,
    productCode: 'ALPASBasic',
  ),
  twelveMonths(
    months: 12,
    productCode: 'ADV12Apt',
  ),
  lifetime(
    months: 0,
    productCode: 'ADVLife',
  );

  const PurchasePlan({
    required this.months,
    required this.productCode,
  });

  final int months;
  final String productCode;

  String label({required bool isEnglish}) {
    if (this == PurchasePlan.lifetime) {
      return isEnglish ? 'Lifetime' : 'வாழ்நாள்';
    }
    if (isEnglish) {
      return '$months Months';
    }
    return months == 6 ? '6 மாதம்' : '12 மாதம்';
  }
}
