# ALP Astrology Monorepo

Production-ready monorepo for the ALP Astrology platform — offline-first astrology software for professional astrologers.

## Structure

```
alp_astrology/
├── apps/
│   └── mobile_app/          # Flutter mobile application
├── packages/
│   ├── alp_domain/          # Shared domain models
│   ├── alp_engine/          # Calculation engine contracts & pipeline
│   ├── alp_database/        # Isar local database layer
│   ├── alp_licensing/       # Offline licensing architecture
│   └── alp_reports/         # Report generation contracts
├── docs/                    # Architecture, datasets, requirements
├── tools/
│   └── validation_tool/     # Engine validation against datasets
└── melos.yaml
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x)
- [Melos](https://melos.invertase.dev/) for monorepo management

```bash
dart pub global activate melos
```

## Getting Started

```bash
cd alp_astrology
melos bootstrap
```

### Run the mobile app

```bash
cd apps/mobile_app
flutter run
```

## Packages

| Package | Description |
|---------|-------------|
| `alp_domain` | Immutable domain models (birth details, horoscope results, etc.) |
| `alp_engine` | Engine contracts, validators, calculation pipeline (no formulas yet) |
| `alp_database` | Isar collections and database contracts |
| `alp_licensing` | Offline activation and license validation contracts |
| `alp_reports` | Report generation contracts |
| `validation_tool` | Dataset-driven engine validation pipeline |

## Melos Commands

| Command | Description |
|---------|-------------|
| `melos bootstrap` | Install dependencies across all packages |
| `melos run analyze` | Static analysis in all packages |
| `melos run test` | Run tests where `test/` exists |
| `melos run format` | Format all Dart sources |

## Migration Notes

The original Flutter project at the repository root (`../`) has been merged into `apps/mobile_app/`. Original root files are preserved. See [docs/MIGRATION_PLAN.md](docs/MIGRATION_PLAN.md) for details.

Preserved legacy folder tree from the root app: `apps/mobile_app/lib/migrated_root_lib/`.

## Architecture Principles

- **Clean Architecture** in the mobile app (`data` / `domain` / `presentation`)
- **Riverpod** for state management
- **Isar** for offline persistence (codegen pending)
- **No astrology formulas** in scaffold — contracts and placeholders only

## License

Proprietary — RelieTech
