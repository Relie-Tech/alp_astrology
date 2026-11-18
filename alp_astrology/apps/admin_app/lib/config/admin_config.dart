/// Internal admin app configuration.
///
/// Authorized PINs for Admin access:
/// - Primary Admin PIN: 862400
/// - Secondary Admin PIN: 556156
abstract final class AdminConfig {
  static const String masterAdminPin = '862400';
  static const String secondaryAdminPin = '556156';

  static const List<String> authorizedPins = [
    masterAdminPin,
    secondaryAdminPin,
  ];

  static const String adminPin = masterAdminPin;
}
