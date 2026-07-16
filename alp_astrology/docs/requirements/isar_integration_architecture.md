# Isar Integration Architecture (Mobile App)

This document defines the offline-first Isar architecture for `apps/mobile_app`.

## Collections

- `ClientCollection`
- `HoroscopeCollection`
- `ReportCollection`
- `LicenseCollection`

## Layers

For each feature:

- **Domain**: repository interfaces
- **Data**: local datasource contracts + local repository architecture

## Local Datasource Contracts

- `ClientLocalDataSource`
- `HoroscopeLocalDataSource`
- `ReportLocalDataSource`
- `LicenseLocalDataSource`

## Repository Interfaces

- `ClientManagementRepository`
- `HoroscopeRepository`
- `ReportsRepository`
- `LicensingRepository`

## Provider Wiring Pattern

- `isarDatabaseProvider` (database entry point)
- datasource providers per collection
- repository providers per feature

## Notes

- This is architecture-only.
- No business logic or feature behavior is implemented.
- Collection adapters/queries and mapping logic are intentionally left for implementation phase.

