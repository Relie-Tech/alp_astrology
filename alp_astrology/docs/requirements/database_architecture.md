# ALP Astrology Database Architecture (Design Only)

This document defines the foundational data architecture for ALP Astrology.
It is intentionally design-only and does not include SQL, ORM models, or runtime code.

## Scope

The design covers these core entities:

- Clients
- Horoscope Calculations
- Reports
- Licenses
- Backups

---

## Design Principles

- Keep core records auditable (`created_at`, `updated_at`).
- Separate operational data (clients/calculations/reports) from administrative data (licenses/backups).
- Support deterministic re-generation by storing calculation input snapshots.
- Prefer immutable historical records for calculations and generated reports.

---

## Entities

## 1) Clients

Represents astrologer-managed person records for whom calculations are run.

Suggested attributes:

- `client_id` (PK, UUID/string)
- `full_name`
- `date_of_birth` (ISO date)
- `birth_time` (ISO/local time)
- `birth_place` (text)
- `latitude` (decimal)
- `longitude` (decimal)
- `timezone` (IANA TZ, e.g. `Asia/Kolkata`)
- `phone_number` (optional)
- `email` (optional)
- `notes` (optional)
- `is_active` (boolean, soft status)
- `created_at`
- `updated_at`

Notes:

- Birth input fields are stored directly for traceability.
- Geolocation fields are required for engine reproducibility.

---

## 2) Horoscope Calculations

Stores each calculation run, including input snapshot and engine metadata.

Suggested attributes:

- `calculation_id` (PK, UUID/string)
- `client_id` (FK -> Clients)
- `calculation_type` (enum-like: `horoscope`, `alp`, `arp`, `dasha`, etc.)
- `engine_version` (text)
- `input_snapshot_json` (JSON blob of normalized input)
- `result_snapshot_json` (JSON blob of computed result)
- `status` (`queued`, `success`, `failed`)
- `error_message` (optional)
- `started_at`
- `completed_at` (optional)
- `created_at`

Notes:

- Keep result snapshots immutable after success.
- `input_snapshot_json` ensures historical reproducibility even if client profile changes later.

---

## 3) Reports

Represents user-facing generated outputs (PDF/JSON/export summaries) derived from calculations.

Suggested attributes:

- `report_id` (PK, UUID/string)
- `client_id` (FK -> Clients)
- `calculation_id` (FK -> Horoscope Calculations, optional for merged reports)
- `report_type` (e.g. `summary`, `detailed`, `alp_report`)
- `title`
- `format` (`pdf`, `json`, `html`, etc.)
- `storage_path` (local/remote path reference)
- `content_hash` (optional integrity hash)
- `generated_at`
- `generated_by` (system/user id)
- `created_at`

Notes:

- Reports may be regenerated from calculations but should remain historically referential.

---

## 4) Licenses

Tracks product licensing state for app/module access.

Suggested attributes:

- `license_id` (PK, UUID/string)
- `license_key` (unique)
- `licensed_to` (person/org)
- `plan_name`
- `issued_at`
- `expires_at`
- `status` (`active`, `expired`, `revoked`)
- `last_validated_at` (optional)
- `validation_source` (optional: offline/online)
- `created_at`
- `updated_at`

Notes:

- Keep validation timestamps for audit and troubleshooting.

---

## 5) Backups

Metadata ledger for snapshot/export backup operations.

Suggested attributes:

- `backup_id` (PK, UUID/string)
- `backup_type` (`full`, `incremental`, `manual_export`)
- `scope` (e.g. `all_clients`, `reports_only`)
- `storage_path`
- `checksum` (optional)
- `size_bytes` (optional)
- `status` (`in_progress`, `success`, `failed`)
- `started_at`
- `completed_at` (optional)
- `error_message` (optional)
- `created_by` (system/user)
- `created_at`

Notes:

- Backups are operationally separate from business entities but linked for governance.

---

## Relationship Summary

- One **Client** can have many **Horoscope Calculations**.
- One **Client** can have many **Reports**.
- One **Horoscope Calculation** can generate zero or many **Reports**.
- **Licenses** are system-level; may optionally be linked to generated reports or calculations via audit fields.
- **Backups** are system-level records and can reference exported datasets across multiple entities.

---

## ER Diagram (Markdown / Mermaid)

```mermaid
erDiagram
    CLIENTS ||--o{ HOROSCOPE_CALCULATIONS : has
    CLIENTS ||--o{ REPORTS : owns
    HOROSCOPE_CALCULATIONS ||--o{ REPORTS : produces

    LICENSES {
      string license_id PK
      string license_key
      string licensed_to
      string plan_name
      datetime issued_at
      datetime expires_at
      string status
      datetime last_validated_at
      datetime created_at
      datetime updated_at
    }

    BACKUPS {
      string backup_id PK
      string backup_type
      string scope
      string storage_path
      string checksum
      int size_bytes
      string status
      datetime started_at
      datetime completed_at
      string error_message
      string created_by
      datetime created_at
    }

    CLIENTS {
      string client_id PK
      string full_name
      date date_of_birth
      time birth_time
      string birth_place
      decimal latitude
      decimal longitude
      string timezone
      string phone_number
      string email
      string notes
      bool is_active
      datetime created_at
      datetime updated_at
    }

    HOROSCOPE_CALCULATIONS {
      string calculation_id PK
      string client_id FK
      string calculation_type
      string engine_version
      json input_snapshot_json
      json result_snapshot_json
      string status
      string error_message
      datetime started_at
      datetime completed_at
      datetime created_at
    }

    REPORTS {
      string report_id PK
      string client_id FK
      string calculation_id FK
      string report_type
      string title
      string format
      string storage_path
      string content_hash
      datetime generated_at
      string generated_by
      datetime created_at
    }
```

---

## Future Extensions (Optional)

- `users` table for multi-astrologer deployments.
- `audit_logs` table for compliance and traceability.
- `sync_jobs` table if offline-first multi-device sync is introduced.
- `report_templates` table for configurable report layouts.

