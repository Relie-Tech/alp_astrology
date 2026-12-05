# ALP AstroCalc – iOS Crash Investigation, Fix & Verification Report

## 1. Original Apple Rejection Details

- **App Name:** ALP AstroCalc (`com.relietech.alpastrocalc`)
- **Submitted Version:** `1.0.19` (Build `23`)
- **Platform:** iOS
- **Rejection Guideline:** Guideline 2.1 – Performance: App Completeness
- **Apple Review Feedback:** *"The app crashed after the initial launch. Apps that crash negatively impact users."*

---

## 2. Identified Crash Root Cause

### Primary Root Cause: Invalid Isar Collection Schema IDs Causing Broken DB Instance & Unhandled `LateInitializationError`
All six generated Isar schema files in `alp_astrology/packages/alp_database/lib/src/isar/collections/*.g.dart` contained invalid sequential/arbitrary integer collection IDs instead of the 64-bit `xxh3(isarName)` hashes required by `isar` `3.1.0+1`:

| Collection | Invalid `id` (Before) | Valid `xxh3` `id` (After) |
|---|---|---|
| `ClientCollectionSchema` | `3` | `-9186795106410993555` |
| `HoroscopeCollectionSchema` | `1` | `2618843125194316401` |
| `HoroscopeNotesCollectionSchema` | `18` | `6337268110629738744` |
| `LicenseCollectionSchema` | `4` | `-1183856887212653118` |
| `LocationCollectionSchema` | `2` | `-8663811690448780975` |
| `ReportCollectionSchema` | `10` | `8738112808998542124` |

### Secondary Contributing Factors Found
1. **Partially-initialized `IsarImpl` retained on open failure** (`alp_astrology/apps/mobile_app/lib/core/database/isar/isar_database_impl.dart`): In `isar` `openIsar()`, `IsarImpl(name, ptr)` registers `'alp_astrology'` in `Isar._instances` before `_initializeInstance()` calls `isar.attachCollections(cols)`. When `_initializeInstance()` threw `IsarError: IllegalArg: Collection id is invalid..`, `IsarDatabaseImpl.open()` caught the error, attempted auto-recovery (`Isar.getInstance('alp_astrology')`), failed again, and `createIsarProviderOverrides()` still overrode `isarDatabaseProvider` with the failed `IsarDatabaseImpl`.
2. **Unhandled async exception in `ClientsNotifier.loadClients()`** (`alp_astrology/apps/mobile_app/lib/features/client_management/presentation/providers/clients_provider.dart`): `build()` called `unawaited(loadClients())` without `try/catch`, which propagated `LateInitializationError: Field '_collections@1134212336' has not been initialized` as an unhandled Dart VM exception immediately on startup.
3. **Unchecked `FirebaseAuth.instance` access in `CloudSyncService`** (`alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart`): `currentUser`, `isAuthenticated`, and `userIdentifier` accessed `FirebaseAuth.instance` directly without verifying `Firebase.apps.isNotEmpty`.
4. **Missing `PlatformDispatcher.instance.onError` handler** (`alp_astrology/apps/mobile_app/lib/entry.dart`): Uncaught asynchronous platform errors were not intercepted at the top level.
5. **Merge conflict markers in `alp_astrology/apps/mobile_app/pubspec.yaml`**: Lines 5–9 contained unresolved git conflict markers around `version`.

---

## 3. Crash Reproduction Steps

1. Built the app for iOS Simulator (`flutter build ios --simulator`) prior to fixing the schemas.
2. Uninstalled any prior app container (`xcrun simctl uninstall <SIM> com.relietech.alpastrocalc`) and performed a fresh install.
3. Launched the app on iPhone 17 Pro Simulator (iOS 26.5) and inspected simulator logs via `xcrun simctl spawn <SIM> log show`.
4. Observed exact startup failure logs:
   - `[IsarDatabaseImpl] Initial open failed (IsarError: IllegalArg: Collection id is invalid..). Attempting auto-recovery...`
   - `[IsarDatabaseImpl] Auto-recovery failed: IsarError: IllegalArg: Collection id is invalid..`
   - `[ERROR:flutter/runtime/dart_vm_initializer.cc(40)] Unhandled Exception: LateInitializationError: Field '_collections@1134212336' has not been initialized.`
   - `[LocationLocalDataSourceImpl] insertAll error: LateInitializationError: Field '_collections@1134212336' has not been initialized.`

---

## 4. Files Inspected

- `/Users/mac/StudioProjects/alp_astrology/pubspec.yaml`
- `/Users/mac/StudioProjects/alp_astrology/lib/main.dart`
- `/Users/mac/StudioProjects/alp_astrology/ios/Runner/AppDelegate.swift`
- `/Users/mac/StudioProjects/alp_astrology/ios/Runner/Info.plist`
- `/Users/mac/StudioProjects/alp_astrology/ios/Podfile`
- `/Users/mac/StudioProjects/alp_astrology/ios/Runner.xcodeproj/project.pbxproj`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/pubspec.yaml`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/entry.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/main.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/firebase_options.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/app/app.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/app/bootstrap/app_bootstrap.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/app/providers/isar_providers.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/core/database/isar/isar_database_impl.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/core/services/app_update_service.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/dashboard/presentation/pages/splash_page.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/dashboard/presentation/pages/main_dashboard_page.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/dashboard/presentation/pages/home_page.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/client_management/presentation/providers/clients_provider.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/client_management/data/datasources/client_local_datasource_impl.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/location/presentation/providers/countries_provider.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/location/data/repositories/location_repository_local.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/location/data/services/location_seeder.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/location/data/services/location_index_cache.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/licensing/presentation/controllers/app_license_controller.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/licensing/domain/license_unlock_service.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/licensing/data/local_license_store.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/settings/presentation/controllers/app_language_controller.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/apps/mobile_app/lib/features/settings/presentation/controllers/app_calculation_preferences_controller.dart`
- `/Users/mac/StudioProjects/alp_astrology/alp_astrology/packages/alp_database/lib/src/isar/collections/*.g.dart`

---

## 5. Files Modified

1. `alp_astrology/packages/alp_database/lib/src/isar/collections/client_collection.g.dart` (regenerated via `build_runner`)
2. `alp_astrology/packages/alp_database/lib/src/isar/collections/horoscope_collection.g.dart` (regenerated via `build_runner`)
3. `alp_astrology/packages/alp_database/lib/src/isar/collections/horoscope_notes_collection.g.dart` (regenerated via `build_runner`)
4. `alp_astrology/packages/alp_database/lib/src/isar/collections/license_collection.g.dart` (regenerated via `build_runner`)
5. `alp_astrology/packages/alp_database/lib/src/isar/collections/location_collection.g.dart` (regenerated via `build_runner`)
6. `alp_astrology/packages/alp_database/lib/src/isar/collections/report_collection.g.dart` (regenerated via `build_runner`)
7. `alp_astrology/apps/mobile_app/lib/core/database/isar/isar_database_impl.dart`
8. `alp_astrology/apps/mobile_app/lib/features/client_management/presentation/providers/clients_provider.dart`
9. `alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart`
10. `alp_astrology/apps/mobile_app/lib/entry.dart`
11. `alp_astrology/apps/mobile_app/pubspec.yaml` (resolved merge conflict markers & bumped build number to `1.0.19+24`)
12. `pubspec.yaml` (bumped build number to `1.0.19+24`)

---

## 6. Exact Code Changes

1. **Regenerated Isar Schemas** (`dart run build_runner build --delete-conflicting-outputs` in `alp_astrology/packages/alp_database`):
   - Updated all 6 `CollectionSchema` definitions to use valid `xxh3` 64-bit collection IDs.
2. **`IsarDatabaseImpl.open()`**:
   - Wrapped `existingInstance.close(deleteFromDisk: true)` in a `try/catch` inside auto-recovery so a partially-initialized `Isar` instance cannot abort cleanup and file deletion.
3. **`ClientsNotifier.loadClients()`**:
   - Added `import 'package:flutter/foundation.dart';` and wrapped `repository.getClients()` in `try/catch` so `unawaited(loadClients())` in `build()` never throws an unhandled exception.
4. **`CloudSyncService`**:
   - Added `import 'package:firebase_core/firebase_core.dart';` and `_isFirebaseReady` guard in `currentUser`, `isAuthenticated`, and `userIdentifier`.
5. **`entry.dart`**:
   - Added `import 'dart:ui';` and `PlatformDispatcher.instance.onError` handler to log and contain unexpected async platform errors.
6. **Version Bump**:
   - Resolved conflict markers in `alp_astrology/apps/mobile_app/pubspec.yaml` and updated both `pubspec.yaml` files from `1.0.19+23` to `1.0.19+24`.

---

## 7. Why the Crash Occurred

When `Isar.open()` ran on iOS, Isar's Rust core (`libisar`) hashed each collection name with `xxh3` and then Dart's `_initializeInstance()` requested each collection by `schema.id`. Because the `.g.dart` files had invalid IDs (`1`, `2`, `3`, `4`, `10`, `18`), `isar_instance_get_collection` failed on every launch with `IsarError: IllegalArg: Collection id is invalid..`. Because `IsarImpl` had already registered `'alp_astrology'` before `_initializeInstance()` threw, subsequent database calls retrieved an uninitialized `IsarImpl` whose `late final _collections` threw an unhandled `LateInitializationError`, crashing the app immediately after initial launch.

---

## 8. How the Fix Resolves It

Regenerating the schemas via `isar_generator` restores the exact `xxh3` collection IDs expected by `libisar`, allowing `Isar.open()` to succeed cleanly on first launch, attach all 6 collections, seed all 33,732 offline locations, and load client records without error. The added error guards in `IsarDatabaseImpl`, `ClientsNotifier`, `CloudSyncService`, and `entry.dart` ensure any future transient DB, Firebase, or async platform error degrades gracefully rather than crashing at startup.

---

## 9. Test Cases Executed

| Test Case | Environment | Result |
|---|---|---|
| Fresh install & first launch without local data | iOS Simulator (iPhone 17 Pro, iOS 26.5) | **PASS** – Isar opened cleanly, seeded 244 countries / 33,732 locations, transitioned from `SplashPage` to `MainDashboardPage` (`selectedIndex = 0`) with zero exceptions |
| Force close & returning-user relaunch | iOS Simulator (iPhone 17 Pro, iOS 26.5) | **PASS** – Process remained alive (`PID 21974`), Isar reopened existing DB, transitioned cleanly to `MainDashboardPage` |
| Static analysis on modified & core packages | CLI (`flutter analyze`) | **PASS** – `No issues found!` on `lib`, `alp_database/lib`, and all modified files |
| iOS Release Archive & IPA Build | Xcode (`flutter build ipa --release`) | **PASS** – Built `Runner.xcarchive` (501.6MB) and `build/ios/ipa` (56.0MB) for `1.0.19+24` |
| Physical iPhone Release testing | Physical iPhone (`00008110-0016095236C1401E`) | **NOT EXECUTED** – Device was offline / not connected (`== Devices Offline ==` in `xctrace list devices`) |

---

## 10. Test Results

- **Fresh Install (Simulator):** Zero `IsarError`, zero `LateInitializationError`, zero unhandled Flutter exceptions. Location seeder completed (`33732 locations active`), `MainDashboardPage` rendered.
- **Returning-User Relaunch (Simulator):** Relaunched cleanly after `simctl terminate`, verified screenshot of `SplashPage` and syslog transition to `MainDashboardPage`.
- **Offline / Slow Internet / Background-Foreground / Auth / Permission Denied:** Not separately automated on a physical device; code-level guards verified for offline startup (Isar, `LocationSeeder`, `LocationIndexCache`, `AppUpdateService`, `CloudSyncService`).

---

## 11. Physical Device Testing Status

**Not executed.** `xcrun xctrace list devices` showed `Mac ’s iPhone (18.5) (00008110-0016095236C1401E)` under `== Devices Offline ==`. No physical iPhone was connected during this session, so physical-device Release testing must be performed before uploading to App Store Connect.

---

## 12. Flutter Analyze Results

- **Targeted analysis** (`flutter analyze lib alp_astrology/packages/alp_database/lib ...` on all modified files): **`No issues found!`** (3.5s)
- **Full workspace `flutter analyze`**: **315 pre-existing issues** in unrelated monorepo test/tool files (`alp_astrology/apps/admin_app/test/admin_auth_test.dart`, `alp_astrology/packages/alp_licensing/test/signed_unlock_codec_test.dart` missing `test` package imports, `alp_astrology/tools/validation_tool/lib/validation_tool.dart`). Zero issues in any modified files or `alp_database`.

---

## 13. iOS Release Build Results

- `flutter clean` → Succeeded
- `flutter pub get` → Succeeded (`alp_mobile_app 1.0.19+24`)
- `flutter build ipa --release` → **Succeeded**
  - `Runner.xcarchive`: `501.6MB`
  - `build/ios/ipa`: `56.0MB`
  - Version: `1.0.19`, Build: `24`, Deployment Target: `15.0`, Bundle ID: `com.relietech.alpastrocalc`

---

## 14. Final Version and Build Number

- **Marketing Version:** `1.0.19`
- **Build Number:** `24` (`1.0.19+24`)

---

## 15. Remaining Issues / Warnings

1. **Google Sign-In / `GoogleService-Info.plist` on iOS:** `ios/Runner/` does not contain `GoogleService-Info.plist` or `GIDClientID` / `CFBundleURLTypes` in `Info.plist`. `Firebase.initializeApp` works via `DefaultFirebaseOptions.ios`, and `CloudSyncService` is now guarded at startup, but tapping **Sign in with Google** inside Cloud Backup on iOS will require `GIDClientID` / `GoogleService-Info.plist` to be configured if Google Sign-In is used on iOS.
2. **Pre-existing `flutter analyze` errors** in `alp_licensing/test/signed_unlock_codec_test.dart` and `admin_app/test/admin_auth_test.dart` (unrelated to iOS mobile runtime).
3. **Xcode asset warning:** `Launch image is set to the default placeholder icon.` (non-blocking).

---

## 16. Manual Steps Required Before App Store Submission

1. Connect a physical iPhone (iOS 15.0+) and install/test the Release build (`1.0.19+24`) on-device (fresh install, offline launch, login with test unlock code, navigation, and relaunch).
2. Upload `build/ios/ipa/*.ipa` to App Store Connect via **Transporter** or `xcrun altool` (do not submit build 23 again).
3. In App Store Connect, select **Build 24** (`1.0.19`), verify App Information / App Privacy / Sign-In Notes, and submit for App Review.
