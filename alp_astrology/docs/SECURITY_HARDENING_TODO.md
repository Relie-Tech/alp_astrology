# ALP Astrology — Security Review & Hardening TODO

**தேதி:** 29 ஜூன் 2026  
**Status:** Documented only — **production launch-ku munnaadi implement pannanum** (kadaisiya)  
**Related:** [offline_licensing_architecture.md](requirements/offline_licensing_architecture.md)

---

## சுருக்கம் (Summary)

App **offline-first** astrology tool — server hack risk kammi. Aana **paid unlock bypass**, **client data privacy**, **ALP logic extraction** areas-la production-ku munnaadi harden pannanum.

| Area | Risk | Priority |
|------|------|----------|
| Paid unlock / licensing | **High** | P0 — launch-ku munnaadi |
| ALP calculation logic theft | Medium | P1 |
| Client birth data (local DB) | Medium | P1 |
| Release build / obfuscation | Medium | P1 |
| Remote server attack | Low | — |

---

## நல்ல பக்கம் (What's OK today)

- **Offline app** — no cloud user accounts; password leak risk illa
- **Client data** phone-la mattum (Isar) — internet leak risk kammi
- **Unlock code format** — `ALP1.<payload>.<signature>` with HMAC-SHA256 + constant-time compare (`SignedUnlockCodec`)
- **Expiry check** — expired codes reject aagudhu
- **No API keys** in mobile codebase (grep verified Jun 2026)

---

## Weak spots (code review findings)

### 1. Signing secret app-la hardcoded — **P0**

**File:** `packages/alp_licensing/lib/src/crypto/alp_license_signing.dart`

```dart
static const String signingSecret =
    'ALP-DEV-SIGNING-KEY-CHANGE-BEFORE-PRODUCTION-v1';
```

**Problem:** Same secret mobile app + admin unlock tool-la irukku. APK decompile pannina fake unlock codes generate panna vaaippu irukku.

**Note:** Code comment already says *"Replace before production launch"* — innum change pannala.

---

### 2. Paid check client-side only — **P0**

**Files:**
- `apps/mobile_app/lib/features/licensing/presentation/controllers/app_license_controller.dart` — `isPaidVersionNotifier`
- `apps/mobile_app/lib/features/dashboard/presentation/pages/home_page.dart` — Panchangam, Marriage gates
- `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart` — planet degrees gate

**Problem:** UI/navigation level lock mattum. Rooted device / debugger-la bypass try panna mudiyum.

---

### 3. License stored as plain JSON in SharedPreferences — **P0**

**File:** `apps/mobile_app/lib/features/licensing/data/local_license_store.dart`

**Problem:**
- Key: `app_license_record` — JSON with `expiresAt`, `isActive`, `unlockCode`, etc.
- Rooted phone-la manual edit try panna chance
- `app_paid_unlocked` bool save aagudhu but load path uses record (not bool directly)

---

### 4. License not re-verified on app start — **P0**

**File:** `apps/mobile_app/lib/features/licensing/domain/license_unlock_service.dart`

**Current `loadActiveRecord()` behaviour:**
- JSON parse + `expiresAt` check + `isActive` check
- **Does NOT** re-run `SignedUnlockCodec.verifyUnlockCode()` on stored unlock code
- **Does NOT** validate `deviceFingerprint` matches current device

**Design doc says** one-license-one-device (`offline_licensing_architecture.md`) — implementation incomplete on reload.

---

### 5. Weak device fingerprint — **P1**

**File:** `apps/mobile_app/lib/features/licensing/data/local_license_store.dart`

```dart
return 'alp-$stamp-${stamp % 100000}';
```

**Problem:** Real device ID illa; reinstall-la new fingerprint. True device binding illa.

---

### 6. ALP / horoscope engine fully client-side — **P1**

**Location:** `apps/mobile_app/lib/features/horoscope/engine/`, `packages/alp_engine/`

**Problem:** Proprietary ALP logic APK-la irukku. Skilled reverse engineer extract/copy panna mudiyum. Mobile apps-ku common limitation.

---

### 7. Client birth data unencrypted locally — **P1**

**Files:**
- `apps/mobile_app/lib/features/client_management/data/datasources/client_local_datasource_impl.dart`
- Isar via `packages/alp_database/`

**Problem:** Name, DOB, place plain local DB. Phone lost / rooted device / backup extract = readable.

---

### 8. Release build not production-hardened — **P1**

**File:** `apps/mobile_app/android/app/build.gradle.kts`

**Problem:**
- Release uses **debug signing** (`signingConfig = signingConfigs.getByName("debug")`)
- No `--obfuscate` / split debug info documented for release builds

---

## Implementation checklist (kadaisiya pannanum)

### P0 — Before production launch

- [ ] **Replace dev signing secret** — secret app-la embed pannadheenga
  - Option A: Server-side unlock verification (online once at activation)
  - Option B: Google Play / App Store in-app purchase + receipt validation
  - Option C: Asymmetric signing (private key admin-only; public key in app only)
- [ ] **Re-verify license on every app start**
  - Call `SignedUnlockCodec.verifyUnlockCode(storedCode)` in `loadActiveRecord()`
  - Reject tampered / expired records; clear invalid state
- [ ] **Device binding on load**
  - Compare stored `deviceFingerprint` with current device fingerprint
  - Implement real fingerprint (Android ID + secure storage, or platform-specific)
- [ ] **Remove or lock down** deprecated `setPaidVersionUnlocked()` in `app_license_controller.dart`
- [ ] **Production release signing** — proper keystore, not debug keys

### P1 — Soon after launch

- [ ] **Flutter release obfuscation**
  ```bash
  flutter build apk --release --obfuscate --split-debug-info=build/debug-info
  ```
- [ ] **Sensitive local data** — consider SQLCipher / Isar encryption / Android Keystore for client records
- [ ] **Paid feature gates** — duplicate critical checks deep in feature code, not only navigation
- [ ] **Security review** of admin unlock tool — signing key only on trusted admin machine

### P2 — Optional / long-term

- [ ] Move critical ALP calculations to server API (trade-off: offline USP vs IP protection)
- [ ] Certificate pinning if online activation API added
- [ ] Periodic license re-check (e.g. monthly) if online validation added

---

## Key file reference

```
packages/alp_licensing/lib/src/crypto/alp_license_signing.dart      ← signing secret
packages/alp_licensing/lib/src/crypto/signed_unlock_codec.dart        ← HMAC verify
apps/mobile_app/lib/features/licensing/data/local_license_store.dart  ← persistence
apps/mobile_app/lib/features/licensing/domain/license_unlock_service.dart
apps/mobile_app/lib/features/licensing/presentation/controllers/app_license_controller.dart
tools/unlock_admin/bin/generate_unlock.dart                           ← admin code gen
apps/mobile_app/android/app/build.gradle.kts                          ← release signing
```

---

## Bottom line

Normal users-ku app safe. **Paid unlock system current dev state-la bypass vaaippu irukku** — production release-ku munnaadi P0 items mandatory.

*Last updated: 29 June 2026. Implement pannumbodhu indha doc-a update pannunga.*
