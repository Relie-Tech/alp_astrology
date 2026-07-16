# ALP Astrology — இதுவரை செய்யப்பட்ட வேலை (Work Done So Far)

**கடைசி புதுப்பிப்பு:** 29 ஜூன் 2026  
**Repository:** `d:\Krithika\alp\alp_astrology\`  
**Platform:** Flutter monorepo (Android primary; Windows/macOS/iOS scaffold உள்ளது)

---

## சுருக்கம் (Executive Summary)

ALP Astrology என்பது professional astrologers-க்கான **offline-first** astrology mobile app. Monorepo architecture-ல் கட்டமைக்கப்பட்டுள்ளது. இதுவரை:

- **Horoscope (ஜாதகம்)** — Swiss Ephemeris + Lahiri ayanamsa மூலம் Lagnam, 9 grahas, Rasi chart, Navamsa chart, birth nakshatra, **Vimshottari dasha** (5-level hierarchy) முழுமையாக implement செய்யப்பட்டுள்ளது.
- **Panchangam (பஞ்சாங்கம்)** — Hora, Mukkuna Velai, Panchabhoota, Pancha Pakshi, Tamil solar month, inauspicious timings போன்ற engine calculators + UI tabs உள்ளன.
- **ALP astrology engine (Lagna Paddathi)** — முன்பு build செய்யப்பட்டது; **29 ஜூன் 2026 அன்று முழுமையாக remove** செய்யப்பட்டது (கீழே விவரம்).
- **App shell** — Home menu, client management, calendar events, licensing, settings, bilingual UI (Tamil/English), premium brand theme.

---

## 1. Monorepo கட்டமைப்பு

```
alp_astrology/
├── apps/
│   ├── mobile_app/       ← Main Flutter app (production target)
│   └── admin_app/        ← Admin scaffold
├── packages/
│   ├── alp_domain/       ← Shared domain models
│   ├── alp_engine/       ← Calculation engines (ephemeris, panchangam, vimshottari rules, age)
│   ├── alp_database/     ← Isar local DB collections
│   ├── alp_licensing/    ← Offline license signing/validation
│   └── alp_reports/      ← Report generation contracts
├── docs/                 ← Architecture & requirements
└── tools/validation_tool/← Engine validation against datasets
```

**Tooling:** Melos (`melos bootstrap`, `melos run analyze`, `melos run test`)

**Architecture principles:**
- Mobile app: Clean Architecture (`data` / `domain` / `presentation`)
- State: **Riverpod**
- Persistence: **Isar** (collections defined; codegen pending in some areas)
- Original root Flutter project (`d:\Krithika\alp\`) preserved; app runs from `apps/mobile_app/`

---

## 2. Mobile App — Features & Status

| Feature | Route / Entry | Status |
|---------|---------------|--------|
| Home dashboard | `home_page.dart` | ✅ UI + menu grid |
| Horoscope | `horoscope` | ✅ Full calculation + result UI |
| Panchangam | `panchangam` | ✅ Multi-tab panchangam |
| Client management | Client list/add | ✅ Isar-backed CRUD |
| Calendar events | Home calendar section | ✅ Asset JSON (festivals, holidays, muhurtham) |
| Licensing | Unlock flow | ✅ Signed unlock codec |
| Settings / Preferences | Settings pages | ✅ Language, calculation prefs |
| Purchase | Purchase page | ✅ Payment details UI |
| About / Inventor | `inventor_concept_page.dart` | ✅ ALP method overview (informational) |
| ALP Match Making | Menu item | ⏳ Placeholder (no route) |
| Prasannam | Menu item | ⏳ Placeholder |
| Marriage Match | Menu item | ⏳ Placeholder |
| ALP Articles | Menu item | ⏳ Placeholder |

**Bilingual support:** Tamil + English via `AppLanguageBuilder`, `app_localizations`, `AlpTypography`.

**Responsive layout:** `AlpResponsive`, desktop breakpoints, compact chart layout for wide screens.

---

## 3. Horoscope Engine — முழு Pipeline

### 3.1 Calculation sequence

```
BirthDetails
  → LagnamCalculator        (Swiss Ephemeris — ascendant longitude, rasi, degree)
  → PlanetPositionCalculator (9 grahas — Lahiri sidereal)
  → RasiChartGenerator       (whole-sign South Indian chart)
  → NavamsaCalculator        (D9 positions)
  → NavamsaChartGenerator    (whole-sign Navamsa chart)
  → NakshatraCalculator      (Moon-based birth star + pada)
  → DashaCalculator          (Vimshottari MD → AD → PD → Sookshma → Prana)
  → HoroscopeResult          (UI entity)
```

**Key files:**
- Pipeline: `apps/mobile_app/lib/features/horoscope/engine/pipeline/horoscope_calculation_pipeline.dart`
- Providers: `.../presentation/providers/engine_provider.dart`
- Adapter: `.../engine/adapters/engine_adapter.dart`

### 3.2 Swiss Ephemeris integration

- Package: `sweph` (native FFI)
- Ayanamsa: **Lahiri (SE_SIDM_LAHIRI)**
- Grahas: Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn, Rahu (mean node); Ketu derived
- Service: `packages/alp_engine/lib/src/services/swiss_ephemeris_service.dart`
- **Android:** `sweph` native library builds via Gradle — app runs correctly
- **Windows dev machine:** `sweph.dll` missing — ephemeris-dependent tests fail locally; use Android device/emulator for full verification

### 3.3 Vimshottari Dasha (5 levels)

Implemented in mobile app engine layer:

| Level | Engine / Model |
|-------|----------------|
| Mahadasha | `vimshottari_dasha_engine.dart` + `alp_engine` timeline builder |
| Antardasha | `vimshottari_antardasha_engine.dart` |
| Pratyantardasha | Same engine (nested subdivision) |
| Sookshmadasha | Same engine |
| Pranadasha | Same engine |

**Features:**
- Birth balance calculation from Moon nakshatra
- Event-moment dasha refresh (`HoroscopeEventUpdater` → `HoroscopeDashaUpdater`) — **ephemeris re-run இல்லாமல்** reference date மாற்றும்போது dasha மட்டும் update
- Tamil/English labels: `DashaLabelMapper` (e.g. `குரு-1/சந்-2/...`)
- Structural validation: `antardasha_validator.dart`
- Reference-window tests against legacy APK timings (Jupiter/Moon/Venus windows)

### 3.4 Horoscope Result UI — Tabs

`horoscope_result_page.dart`:

| Tab | Content |
|-----|---------|
| Charts (சக்கரம்) | Rasi + Navamsa South Indian charts, graha summary table, meta strips (hora, dasha footer) |
| Planets (கிரகம்) | Longitude, rasi, nakshatra, pada per graha |
| Panchangam | Birth/event day panchangam (horoscope context) |
| Dasha (paid) | Full 5-level hierarchy explorer |

**Event moment navigation:** Toolbar-ல் date/time picker — selected instant-க்கு Vimshottari dasha refresh.

**Chart display styles:**
- `ChartDisplayStyle.standard` — mobile (sign labels, degrees in cells)
- `ChartDisplayStyle.desktopCompact` — desktop/wide layout (compact Tamil labels, corner layout, no degrees in cells)

**Removed (ALP cleanup):** ALP summary box, ALP chart marker (`isAlp`), ALP nakshatra pulli display, ALP dasha.

---

## 4. `alp_engine` Package — Implemented Calculators

| Module | File(s) | Purpose |
|--------|---------|---------|
| Swiss Ephemeris | `swiss_ephemeris_service.dart` | Sidereal longitudes, ascendant |
| Age | `age_calculation_service.dart` | Years/months/days/hours/minutes/seconds from birth |
| Nakshatra | `nakshatra_resolver.dart` | 27 nakshatras, 4 padas from longitude |
| Vimshottari rules | `vimshottari_rules.dart`, `vimshottari_timeline_builder.dart` | MD sequence, durations |
| Panchangam | `panchangam_calculator.dart` | Tithi, nakshatra, yoga, karana, timings |
| Sunrise | `sunrise_service.dart` | Rise/set for location |
| Hora | `hora_calculator.dart` | 12 day + 12 night horas |
| Mukkuna Velai | `mukkuna_velai_calculator.dart` | 16 guna slots sunrise-to-sunrise |
| Panchabhoota | `panchabhoota_calculator.dart` | 5 elements per mukkuna slot |
| Pancha Pakshi | `pancha_pakshi_calculator.dart` | Bird activity yama table |
| Tamil solar | `tamil_solar_calendar.dart`, `tamil_solar_month_service.dart` | Tamil month/day from Sun longitude |
| Inauspicious | `panchanga_constants.dart` | Rahu kaalam, Gulikai, etc. |

**Tests:** 26+ unit tests in `packages/alp_engine/test/` (2 fail on Windows due to missing `sweph.dll`).

**Removed:** Entire `lib/src/alp/` module (ALP Lagna Paddathi engine) and `test/alp/` — see Section 6.

---

## 5. Panchangam UI

Location: `apps/mobile_app/lib/features/panchangam/`

**Tabs available:**
- Day grid / hero card
- Hora
- Mukkuna Velai
- Panchabhoota
- Pancha Pakshi
- Month view
- Kundali (panchangam context)
- Horoscope panchangam tab (embedded in horoscope result)

**Providers:** Day, month, hora, timed slots, pancha pakshi, kundali — each wired to `alp_engine` services.

**Display:** `panchangam_display_mapper.dart` — Tamil/English labels, ALP-style timestamp formatting for transition rows.

---

## 6. ALP Engine — Build History & Removal

### 6.1 What was built (later removed)

ALP (Akshaya Lagna Paddathi) astrology feature was implemented as a separate engine under `packages/alp_engine/lib/src/alp/`:

| File | Role |
|------|------|
| `alp_models.dart` | Types, constants, 9-lord dasha sequence |
| `alp_progression_engine.dart` | Vikalai math (3°=12 min, 900 vikalai/month) |
| `alp_longitude_engine.dart` | Birth lagna + age → ALP longitude |
| `alp_boundary_engine.dart` | Arc geometry + event-anchored calendar |
| `alp_nakshatra_engine.dart` | Rasi/nakshatra/pada/**pulli** |
| `alp_period_engine.dart` | Event-anchored pada/sign windows |
| `alp_dasha_engine.dart` | Independent 9-way recursive ALP dasha |
| `alp_engine.dart` | Facade |

**Mobile integration (also removed):**
- `horoscope_alp_service.dart`
- `horoscope_alp_summary.dart` (UI summary block)
- `alp_display_mapper.dart`
- Chart `isAlp` / `isAlpHouse` markers
- `HoroscopeResult.alpResult` field

**Tests:** 9 tests in `packages/alp_engine/test/alp/` — all deleted with module.

### 6.2 Why removed

User direction (29 Jun 2026): **ALP, ALP nakshatra pulli, ALP dasha related work-ஐ completely remove** செய்ய வேண்டும்.

### 6.3 Current state after removal

- Horoscope shows: **Rasi, Navamsa, Vimshottari only**
- `horoscope_event_updater.dart` — Vimshottari-only refresh
- `ChartDisplayStyle.desktopAlp` renamed → **`desktopCompact`** (layout style only; ALP feature இல்லை)
- App branding (`alp_brand_colors`, `ALP Astrology` title, home menu ALP labels) — **retained** (product name, not calculation feature)

### 6.4 Earlier work in same thread (context)

1. **Test profile analysis** — Thiruvarur birth; Lagnam, lagna pulli, start/end times explained (conceptual, no code).
2. **ALP period bug** — Pada start/end times same-ஆ வரும் issue; independent boundary calculation attempt.
3. **Full ALP rebuild** — Event-anchored periods, vikalai progression, no legacy heuristics; Rasi/Navamsa/Vimshottari/planets untouched.
4. **Complete removal** — Final state documented here.

---

## 7. Other Implemented Modules

### 7.1 Client Management

- Entity: `Client` (name, gender, DOB, place, timezone, etc.)
- Isar collection via `alp_database`
- List page, add page, detail expansion card
- Provider: `clients_provider.dart`
- Tests: repository, mapper, provider

### 7.2 Calendar

- Asset-backed JSON: festivals (TN), holidays (India), muhurtham, ALP special events
- `CalendarRepositoryImpl`, lunar festival resolver
- Home screen upcoming events + day events sheet

### 7.3 Licensing

- Package: `alp_licensing` — signed unlock codec, license signing
- Mobile: `license_unlock_service.dart`, `app_license_controller.dart`
- Paid vs free gating: dasha tab, some horoscope features

### 7.4 Location

- Default birth places, local repository
- Tests for defaults and repository

### 7.5 Shared UI / Theme

- `alp_brand_colors.dart`, `alp_typography.dart`, `alp_neumorphism.dart`
- `alp_form_widgets.dart`, `alp_gradient_app_bar.dart`, `alp_gradient_button.dart`
- `alp_birth_date_input.dart`, responsive grid/screen helpers

---

## 8. Test Coverage Summary

### `packages/alp_engine` (~28 tests)

| Area | Tests |
|------|-------|
| Age calculation | 8 |
| Mukkuna / Panchabhoota | 4 |
| Hora | 4 |
| Pancha Pakshi | 2 |
| Panchangam inauspicious | 3 |
| Tamil solar calendar/month | 5 |
| Swiss Ephemeris | 2 (skip/fail without DLL on Windows) |
| Pipeline placeholder | 1 |

### `apps/mobile_app` — horoscope (~43 tests)

| Area | Tests |
|------|-------|
| Vimshottari antardasha engine | 8+ |
| Vimshottari dasha engine | several |
| Chart data mapper | 4 |
| Dasha label mapper | 2 |
| Desktop chart labels | 3 |
| Planet details mapper | 2 |
| Rasi / Navamsa chart generators | 4 |
| Calculator impls (dasha, nakshatra, navamsa) | several |
| Calculation pipeline | 2 |
| Birth details validation | 1 |

**Note:** Ephemeris integration tests need Android build or `sweph.dll` on Windows.

---

## 9. File Map — Horoscope (Current)

```
apps/mobile_app/lib/features/horoscope/
├── domain/entities/
│   ├── birth_details.dart
│   └── horoscope_result.dart          ← no alpResult
├── engine/
│   ├── pipeline/horoscope_calculation_pipeline.dart
│   ├── calculators/implementations/   ← lagnam, planets, navamsa, nakshatra, dasha
│   ├── services/
│   │   ├── horoscope_event_updater.dart  ← Vimshottari only
│   │   ├── horoscope_dasha_updater.dart
│   │   ├── vimshottari_*_engine.dart
│   │   └── rasi_chart_generator.dart, navamsa_chart_generator.dart
│   └── adapters/engine_adapter.dart
└── presentation/
    ├── pages/horoscope_result_page.dart, birth_details_page.dart
    ├── screens/  ← charts, planets, dasha hierarchy tabs
    ├── widgets/  ← south_indian_chart, chart_house, chart_planet, ...
    ├── mappers/  ← chart_data, dasha_label, planet_details, ...
    └── providers/engine_provider.dart
```

---

## 10. Known Issues & Environment Notes

| Issue | Detail |
|-------|--------|
| Windows `sweph.dll` | Local `flutter test` ephemeris tests fail; Android APK works |
| README outdated line | Root README says "no formulas yet" — horoscope/panchangam formulas are implemented |
| Isar codegen | Some `.g.dart` generation may be pending per migration plan |
| Placeholder menu items | ALP Match, Prasannam, Marriage Match — UI only |
| `alp_domain.AlpResult` | Generic score model — **not** horoscope ALP engine (still exists) |

---

## 11. Run Instructions

```bash
# Monorepo setup
cd alp_astrology
melos bootstrap

# Mobile app (Android recommended)
cd apps/mobile_app
flutter run

# Tests (non-ephemeris pass on Windows)
cd packages/alp_engine
flutter test

cd apps/mobile_app
flutter test test/features/horoscope
```

---

## 12. அடுத்த படிகள் (Not Yet Done)

- ALP Match Making, Prasannam, Marriage Match — feature implementation
- ARP (if planned as separate from removed ALP)
- Report generation (`alp_reports` — contracts only)
- Full Isar codegen + migration completion
- Admin app functionality
- Validation tool dataset runs against production engine
- Re-introduce ALP engine (only if explicitly requested — currently **removed by design**)
- **Security hardening (production launch-ku munnaadi)** — see [SECURITY_HARDENING_TODO.md](SECURITY_HARDENING_TODO.md)
- **Old app parity** — remove sample hardcoding; ephemeris vs golden JSON — see [OLD_APP_PARITY.md](OLD_APP_PARITY.md)

---

## 13. Conversation / Session Reference

Detailed AI-assisted development history for horoscope + ALP work:

- Transcript: `agent-transcripts/bac1ca79-38ce-482f-9000-a40888d841cf.jsonl`

---

*இந்த document project-ன் current snapshot. Code change-க்கு பிறகு இதை update செய்யவும்.*
