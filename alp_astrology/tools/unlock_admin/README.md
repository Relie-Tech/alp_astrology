# ALP Unlock Admin

Offline tool for generating signed unlock codes after manual payment verification.

## Setup

```bash
cd tools/unlock_admin
dart pub get
```

## Generate unlock code

```bash
dart run bin/generate_unlock.dart --request-key "2.4.0::ADV6Apt:user@example.com"
```

Optional issue date (defaults to now, UTC):

```bash
dart run bin/generate_unlock.dart --request-key "2.4.0::ADV12Apt:user@example.com" --issued-at 2026-06-24
```

Send the printed unlock code to the user via WhatsApp. The user pastes it in the Purchase screen.

## Production note

Replace `AlpLicenseSigning.signingSecret` in `packages/alp_licensing` before launch and keep this tool on a trusted admin machine only.
