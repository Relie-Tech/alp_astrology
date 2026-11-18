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
  static const String licenseKeyVersion = '3.4.0';
}

enum PurchasePlan {
  basic(
    price: '2349',
    formattedPrice: 'Rs 2349',
    productCode: 'ALPASBasic',
    titleEnglish: 'Basic Version (Rs 2349)',
    titleTamil: 'Basic Version (Rs 2349)',
    subtitleEnglish: null,
    subtitleTamil: null,
    liveClassNote: null,
    isEnabled: true,
  ),
  threeMonths(
    price: '1500',
    formattedPrice: 'Rs 1500',
    productCode: 'ADV3Apt',
    titleEnglish: '3 months Subscription (Rs 1500)',
    titleTamil: '3 months Subscription (Rs 1500)',
    subtitleEnglish: 'Advanced Version',
    subtitleTamil: 'Advanced Version',
    liveClassNote: '(Provided only in Live Class)',
    isEnabled: true,
  ),
  sixMonths(
    price: '2500',
    formattedPrice: 'Rs 2500',
    productCode: 'ADV6Apt',
    titleEnglish: '6 months Subscription (Rs 2500)',
    titleTamil: '6 months Subscription (Rs 2500)',
    subtitleEnglish: 'Advanced Version',
    subtitleTamil: 'Advanced Version',
    liveClassNote: '(Provided only in Live Class)',
    isEnabled: true,
  ),
  oneYear(
    price: '4500',
    formattedPrice: 'Rs 4500',
    productCode: 'ADV12Apt',
    titleEnglish: '1 year Subscription (Rs 4500)',
    titleTamil: '1 year Subscription (Rs 4500)',
    subtitleEnglish: 'Advanced Version',
    subtitleTamil: 'Advanced Version',
    liveClassNote: '(Provided only in Live Class)',
    isEnabled: true,
  ),
  advancedVersion(
    price: '7500',
    formattedPrice: 'Rs 7500',
    productCode: 'ADVLife',
    titleEnglish: 'Advanced Version',
    titleTamil: 'Advanced Version',
    subtitleEnglish: null,
    subtitleTamil: null,
    liveClassNote: null,
    isEnabled: true,
  ),
  superiorVersion(
    price: '0',
    formattedPrice: 'Coming Soon',
    productCode: 'SUPLife',
    titleEnglish: 'Superior Version',
    titleTamil: 'Superior Version',
    subtitleEnglish: null,
    subtitleTamil: null,
    liveClassNote: null,
    isEnabled: false,
  );

  const PurchasePlan({
    required this.price,
    required this.formattedPrice,
    required this.productCode,
    required this.titleEnglish,
    required this.titleTamil,
    this.subtitleEnglish,
    this.subtitleTamil,
    this.liveClassNote,
    this.isEnabled = true,
  });

  final String price;
  final String formattedPrice;
  final String productCode;
  final String titleEnglish;
  final String titleTamil;
  final String? subtitleEnglish;
  final String? subtitleTamil;
  final String? liveClassNote;
  final bool isEnabled;

  String title({required bool isEnglish}) =>
      isEnglish ? titleEnglish : titleTamil;

  String? subtitle({required bool isEnglish}) =>
      isEnglish ? subtitleEnglish : subtitleTamil;

  String label({required bool isEnglish}) => title(isEnglish: isEnglish);
}
