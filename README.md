# alp

This repository contains the ALP Astrology project.

## Where to work

| Path | Purpose |
|------|---------|
| **`alp_astrology/`** | **Monorepo root** — open this folder in VS Code / Cursor |
| `alp_astrology/apps/mobile_app/` | **Runnable Flutter app** — use `flutter run` here |
| `alp_astrology/packages/` | Shared packages (`alp_domain`, `alp_engine`, etc.) |

The files at this repository root (`lib/`, `test/`, `android/`, `pubspec.yaml`) are the **legacy single-app layout**, preserved unchanged. They are not the active development target.

## Quick start

```bash
cd alp_astrology
dart pub global activate melos   # one-time
melos bootstrap

cd apps/mobile_app
flutter run
```

See [alp_astrology/README.md](alp_astrology/README.md) for full monorepo documentation.
