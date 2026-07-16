# iOS Corrections Checklist — ALP Mobile App

**Last updated:** 16 Jul 2026  
**App:** `apps/mobile_app`  
**Bundle ID:** `com.relietech.alp`  
**Status:** Android primary; iOS scaffold exists — ship prep pending  

Start here tomorrow. Work on a **Mac with Xcode**.

---

## Must (build / App Store)

1. **Mac + Xcode** — iOS cannot be built on Windows. Use real device or simulator.
2. **CocoaPods / first iOS build** — From `apps/mobile_app`:
   ```bash
   flutter pub get
   cd ios && pod install && cd ..
   flutter run -d <ios-device-or-simulator>
   ```
3. **Apple Developer account** — Team, signing certificates, provisioning profiles for `com.relietech.alp`.
4. **Display name + icons**
   - `ios/Runner/Info.plist` currently shows display name **Alp** (Android label is **ALP Astrology**). Align branding.
   - Confirm App Icon set via `flutter_launcher_icons` / Xcode Assets.
5. **App Store Connect** — Privacy policy URL, screenshots, age rating, export compliance questionnaire.

---

## Feature wiring (Android done / iOS incomplete)

6. **Google Sign-In + Drive backup**
   - Add iOS OAuth client / `GIDClientID`.
   - Add URL scheme (reversed client ID) in `Info.plist`.
   - Optionally add `GoogleService-Info.plist`.
   - Test: Backup & Restore → Google Drive sign-in + upload/download.

7. **Share (Kundali PNG)**
   - Code already passes `sharePositionOrigin` (needed for iPad).
   - Device QA: share to Photos / WhatsApp / Files.

8. **Swiss Ephemeris (`sweph`)**
   - Confirm native library loads on iOS.
   - Confirm ephe files path under temp works on device.
   - Test: open a kundali (e.g. Thiruvarur sample) — planets / lagna must calculate.

9. **Isar database**
   - Confirm iOS link + first-launch DB open.
   - Test: add client, reopen app, data persists.

---

## Polish / QA

10. **Safe area / notch / Dynamic Island** — Spot-check result toolbar, charts, share overlay, tab bars.
11. **iOS back swipe** — Nested navigators (result tabs, dasha, settings) should not trap or double-pop oddly.
12. **Privacy usage strings** — Not required yet (no camera/photos permission). If we add photo save later, add `NSPhotoLibrary…` keys to `Info.plist`.
13. **Tamil fonts** — Verify Noto / Google Fonts Tamil on device.
14. **Minimum iOS version** — Currently **13.0** in Xcode project. Decide if plugins/App Store need **14+** bump.

---

## Already in good shape

- Bundle ID set: `com.relietech.alp`
- Share iPad anchor handled in `HoroscopeShareService`
- Portrait + landscape orientations declared in `Info.plist`
- `flutter_launcher_icons` has `ios: true`

---

## Suggested order for tomorrow

1. Mac: `flutter run` on simulator — fix compile/pod errors first  
2. Horoscope calculate (sweph)  
3. Google Drive backup sign-in  
4. Kundali share  
5. Isar persistence  
6. Branding (name + icons)  
7. App Store metadata  

---

## Notes

- Windows machine: can keep Android work; iOS build/signing must wait for Mac.  
- When Mac build fails, paste the first error block and fix one by one from this list.
