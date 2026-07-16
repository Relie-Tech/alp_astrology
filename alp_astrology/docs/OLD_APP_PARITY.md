# Old App Parity — Problem & Plan

**Status:** Active issue (Jun 2026)  
**Golden reference:** [reference/thiruvarur_golden.json](reference/thiruvarur_golden.json)

---

## Problem (headache)

Reference horoscope (**26-DEC-1974 09:20 Thiruvarur**) was used during development. Parts of it were **copied into Dart** instead of always running the ephemeris pipeline:

| Where | What was hardcoded | Risk |
|-------|-------------------|------|
| **UI mapper tests** (`rule1`–`rule5`, chart tests) | Full `HoroscopeResult` with fixed planet signs/degrees | Tests pass; **does not prove** live app matches old app |
| **Engine tests** | Fixed lagna longitude `292.283°…` | ALP math tested against injected lagna, not Swiss Ephemeris output |
| **Production (Lahiri)** | `inventorLahiriParity` = **−1 arcsecond** on all charts | Tuned for one sample; not pure SE Lahiri |
| **Duplicate fixtures** | Same Thiruvarur mock copied in 8+ test files | Drift (e.g. `degree: 22.28` vs exact 22°16′59″) |

**Production app code does NOT embed the sample chart positions.** Lagnam/planets come from Swiss Ephemeris + preferences. Mismatch with old app = **engine/calibration/timezone**, not a hidden mock chart in `lib/`.

---

## What we fixed (structure)

1. **Single UI test fixture** — `apps/mobile_app/test/.../thiruvarur_ui_fixture.dart`  
   Mock chart for Rule/chart **presentation tests only**. Header says TEST ONLY.

2. **Golden JSON** — `docs/reference/thiruvarur_golden.json`  
   Old app expected values; used for parity checks, not runtime.

3. **Lahiri default** — production uses **0″ offset** (pure Swiss Ephemeris Lahiri).  
   Custom ayanamsa in Settings still works. Inventor −1″ kept as named constant for experiments, not default.

4. **Parity test** — `thiruvarur_ephemeris_parity_test.dart`  
   Runs real lagnam calculator vs golden JSON; documents gap until green.

---

## How to match old app (next steps)

1. Run parity test on device/CI with Swiss Ephemeris DLL available.
2. Compare **every field** (lagna DMS, 9 grahas, ALP at event, dasha, Rule 1–5) vs old app screenshot/export.
3. If lagna off → timezone, ayanamsa, or house system — **not** Rule chart UI.
4. If ALP off but lagna OK → progression/vikalai calibration in `AlpProgressionCalibration`.
5. Add more golden JSON profiles (not just Thiruvarur) once one profile is green.

---

## Do NOT

- Hardcode planet positions in `lib/` for “matching” old app.
- Copy reference longitudes into mapper tests and treat as production truth.
- Tune global calibration to one chart without validation dataset.

---

## Old app settings (from user screenshots — Jul 2026)

Reference profile: **Krithika · 26-DEC-1974 09:20 · THIRUVARUR · event 02-JUL-2026 09:17:59**

| Setting | Old ALP app | New app (current) | Match? |
|---------|-------------|-------------------|--------|
| Ayanamsa | **Lahiri** (manual offset **0**) | Lahiri `SE_SIDM_LAHIRI`, offset 0 | ✓ |
| Bhava style | **Sripathi Paddati** | Placidus (`Hsys.P`) for ascendant | ✗ check |
| Lunar node | **True** | **Mean** node (`SE_MEAN_NODE`) | ✗ |
| Chart | South Indian | South Indian | ✓ |
| Hora | Sunrise → next sunrise ÷ 24 | Check panchangam prefs | ? |
| Dasha year | Solar **365.2462** days | Vimshottari engine — verify | ? |
| Sunrise | **Tip of disc** | Check panchangam | ? |
| Event time | **02-JUL-2026 09:17:59** | Tests used 01-JUL-2026 09:20 | ✗ (tests only) |

### Golden longitudes (old app table — for validation only)

| Point | Old app |
|-------|---------|
| **Lagnam** | Makara (09s) **22° 16′ 59″** |
| **ALP @ event** | Mithuna (02s) **26° 49′ 51″** |
| Sun | Dhanu 10° 28′ 42″ |
| Moon | Vrishabha 01° 08′ 52″ |
| Mars | Vrischika 17° 16′ 58″ |
| Mercury | Dhanu 14° 06′ 36″ |
| Jupiter | Kumbha 18° 51′ 49″ |
| Venus | Dhanu 22° 33′ 06″ |
| Saturn | Mithuna 22° 49′ 52″ |

**Rule:** These numbers live in `docs/reference/thiruvarur_golden.json` only — **never** in `lib/`.

### Engine work (when coding — not hardcode)

1. **True Rahu/Ketu** option (old app default)
2. **Sripathi bhava** / ascendant policy aligned with old app
3. Parity test: ephemeris output vs golden JSON
4. ALP progression only after birth lagna + planets match

---

*Update this doc when parity test goes green or golden JSON changes.*
