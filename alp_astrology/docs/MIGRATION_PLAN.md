# ALP Astrology Monorepo Migration Plan

## Current State (pre-migration)

| Location | Contents |
|----------|----------|
| `d:\Krithika\alp\` | Standard Flutter app shell: `android/`, `ios/`, `macos/`, `windows/`, `pubspec.yaml` (Hive, l10n), empty `lib/` feature folders |
| `d:\Krithika\alp\alp_astrology\` | Partial monorepo: scaffold `apps/mobile_app`, `packages/*` (no pubspec), `docs/`, `tools/validation_tool` |

## Target State

```
alp_astrology/
├── melos.yaml
├── README.md
├── apps/mobile_app/          ← runnable Flutter app (merged)
├── packages/
│   ├── alp_domain/
│   ├── alp_engine/
│   ├── alp_database/
│   ├── alp_licensing/
│   └── alp_reports/
├── docs/
└── tools/validation_tool/
```

## Migration Steps

### Phase 1 — Preserve & merge Flutter app
1. Copy `android/`, `ios/`, `macos/`, `windows/` from repo root → `apps/mobile_app/`
2. Copy `analysis_options.yaml`, `l10n.yaml` → `apps/mobile_app/`
3. Copy empty root `lib/` folder tree → `apps/mobile_app/lib/migrated_root_lib/` (no code loss)
4. Merge root `pubspec.yaml` dependencies into `apps/mobile_app/pubspec.yaml`
5. Keep original root Flutter files intact (no deletion)

### Phase 2 — Package pubspecs
1. Add `pubspec.yaml` + `analysis_options.yaml` to each package
2. Wire `alp_engine` → `alp_domain` path dependency
3. Wire `alp_database` → `isar`, `alp_domain`
4. Wire `alp_reports` → `alp_domain` (contracts only)
5. Add `tools/validation_tool/pubspec.yaml`

### Phase 3 — Extract database layer
1. Move Isar collections + `IsarDatabase` contract → `packages/alp_database`
2. Update mobile_app datasource imports → `package:alp_database`
3. Leave re-export shims in mobile_app `core/database/isar/` for backward compatibility

### Phase 4 — Monorepo tooling
1. Create `melos.yaml` at `alp_astrology/`
2. Replace root `README.md` with monorepo documentation
3. Add path dependencies from `mobile_app` to all packages

### Phase 5 — Verification
1. `melos bootstrap` (or `melos pub get`)
2. `flutter analyze` in `apps/mobile_app`
3. `dart analyze` in pure Dart packages

## Out of Scope (by design)
- Astrology formula implementation
- Business logic implementation
- Isar `.g.dart` code generation
- Deleting any existing source files

## Rollback
Original root Flutter project files remain at `d:\Krithika\alp\`. Monorepo app runs from `alp_astrology/apps/mobile_app/`.
