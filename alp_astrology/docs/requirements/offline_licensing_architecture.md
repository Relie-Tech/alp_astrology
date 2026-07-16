# ALP Offline Licensing Architecture (Design Only)

This document defines the offline licensing architecture for ALP Astrology.

## Licensing Rule

- One license = one device

## Activation Flow

Install App  
↓  
Generate Activation Request  
↓  
Send Request To Owner  
↓  
Generate Unlock Code  
↓  
Enter Unlock Code  
↓  
Offline Activation

---

## Core Components

## 1) DeviceFingerprintProvider

Responsibility:

- Produce stable device fingerprint for current machine/device.

Type:

- Interface only.

Output:

- `String` fingerprint

---

## 2) ActivationRequest

Responsibility:

- Carry activation request payload generated on client side.

Key fields:

- `request_id`
- `app_id`
- `device_fingerprint`
- `requested_at`
- optional customer metadata

---

## 3) LicenseKeyGenerator

Responsibility:

- Owner/admin side generation of unlock code from activation request.

Type:

- Interface only (no encryption/signing implementation).

Output:

- `ActivationResponse`

---

## 4) ActivationResponse

Responsibility:

- Carry unlock code and licensing metadata back to device.

Key fields:

- `request_id`
- `unlock_code`
- `issued_at`
- `expires_at`
- `plan_name`
- `is_single_device`

---

## 5) LicenseValidator

Responsibility:

- Validate activation response against local device fingerprint.
- Validate persisted license state on subsequent app starts.

Type:

- Interface only.

---

## 6) OfflineActivationService

Responsibility:

- Orchestrate request generation and final offline activation process.

Sequence:

1. Read fingerprint
2. Build activation request
3. Accept owner-provided activation response
4. Validate response
5. Build local `LicenseRecord` for storage layer

Note:

- No encryption or cryptographic algorithm is implemented in this architecture layer.

---

## Reference Package Structure

`packages/alp_licensing/lib/`

- `alp_licensing.dart`
- `src/contracts/`
  - `device_fingerprint_provider.dart`
  - `license_key_generator.dart`
  - `license_validator.dart`
  - `contracts.dart`
- `src/models/`
  - `activation_request.dart`
  - `activation_response.dart`
  - `license_record.dart`
  - `models.dart`
- `src/services/`
  - `offline_activation_service.dart`
  - `services.dart`

