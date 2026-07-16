import 'package:flutter/foundation.dart';

import 'package:alp_licensing/alp_licensing.dart';



import '../../data/local_license_store.dart';

import '../../domain/license_unlock_service.dart';



/// Whether the app is running in paid (unlocked) mode.

final ValueNotifier<bool> isPaidVersionNotifier = ValueNotifier<bool>(false);

enum AppLicenseTier {
  free,
  basic,
  advanced,
  a2;

  bool get showsAdvancedAlpDetails =>
      this == AppLicenseTier.advanced || this == AppLicenseTier.a2;
}

final ValueNotifier<AppLicenseTier> appLicenseTierNotifier =
    ValueNotifier<AppLicenseTier>(AppLicenseTier.free);



/// Active license details when paid mode is enabled.

final ValueNotifier<LicenseRecord?> activeLicenseNotifier =

    ValueNotifier<LicenseRecord?>(null);



/// Loads persisted license state. Defaults to free until unlock is verified.

Future<void> loadAppLicense() async {

  final service = await LicenseUnlockService.open();

  final record = await service.loadActiveRecord();

  activeLicenseNotifier.value = record;

  isPaidVersionNotifier.value = record != null;
  appLicenseTierNotifier.value = _tierFromRecord(record);

}



/// Verifies and persists a pasted unlock code.

Future<LicenseUnlockResult> activateUnlockCode({

  required String unlockCode,

  String? expectedEmail,

}) async {

  final service = await LicenseUnlockService.open();

  final result = await service.activateUnlockCode(

    unlockCode: unlockCode,

    expectedEmail: expectedEmail,

  );



  if (result is LicenseUnlockSuccess) {

    activeLicenseNotifier.value = result.record;

    isPaidVersionNotifier.value = true;
    appLicenseTierNotifier.value = _tierFromRecord(result.record);

  }



  return result;

}



/// Persists paid unlock state after successful license verification.

@Deprecated('Use activateUnlockCode instead')
Future<void> setPaidVersionUnlocked(bool unlocked) async {
  if (unlocked) {
    return;
  }

  isPaidVersionNotifier.value = false;
  activeLicenseNotifier.value = null;
  appLicenseTierNotifier.value = AppLicenseTier.free;

  final store = await LocalLicenseStore.open();
  await store.clear();
}

/// Clears stored license (testing / logout).

Future<void> clearPaidVersionUnlock() async {

  final service = await LicenseUnlockService.open();

  await service.clearLicense();

  activeLicenseNotifier.value = null;

  isPaidVersionNotifier.value = false;
  appLicenseTierNotifier.value = AppLicenseTier.free;

}

AppLicenseTier _tierFromRecord(LicenseRecord? record) {
  final plan = record?.planName.toUpperCase() ?? '';
  // Compatibility: basic plan is generated as `ALPASBasic` in wire format.
  if (plan.startsWith('ALPASBASIC')) {
    return AppLicenseTier.basic;
  }
  if (plan.startsWith('A2')) {
    return AppLicenseTier.a2;
  }
  if (plan.startsWith('ADV')) {
    return AppLicenseTier.advanced;
  }
  if (plan.startsWith('BAS')) {
    return AppLicenseTier.basic;
  }
  return record == null ? AppLicenseTier.free : AppLicenseTier.advanced;
}

