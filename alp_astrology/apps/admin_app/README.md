# ALP Admin App

Internal Android app for generating offline unlock codes. **Not for Play Store.**

## Setup

```bash
cd apps/admin_app
flutter pub get
```

## Change PIN before install

Edit `lib/config/admin_config.dart`:

```dart
static const String adminPin = '862400'; // your secret PIN
```

## Run on admin phone

```bash
flutter run
```

## Build APK (sideload)

```bash
flutter build apk --release
```

APK path:

`build/app/outputs/flutter-apk/app-release.apk`

Install only on trusted admin phones. Do not publish publicly.

## Daily workflow

1. Open **ALP Admin**
2. Enter PIN
3. Paste user **Generated Key** from WhatsApp
4. Tap **Generate Unlock Code**
5. **Copy Code** → send to user on WhatsApp
6. User pastes in **ALP Astrology** → Purchase → Unlock

## Security notes

- Uses the same signing secret as `packages/alp_licensing`
- Replace `AlpLicenseSigning.signingSecret` before production
- Keep APK private — anyone with the APK could extract the signing key
