# AB Tab — Working Understanding (Pending Founder Confirmation)

**Status:** Implemented (Jun 2026) — `AlpAbEngine` + `HoroscopeAbTab`  
**Date:** 6 Jul 2026  
**Source:** Old Akshaya Lagna Paddati app screenshot + user manual calculation notes  
**Golden reference:** `docs/reference/thiruvarur_golden.json` (field `ab` at birth table)

---

## Purpose

After Rule 1–5 tabs, the old app has an **AB** tab that shows:

- AB rasi name (e.g. “AB is மிதுனம்”)
- Active AB period **start → end** datetime
- South Indian rasi chart with **AB** marker (alongside ALP, planets)
- Graha table row: AB longitude (DMS), nakshatra, pada

This document captures our **current understanding** of AB logic until the founder can confirm.

---

## Observed from old app screenshot (Krithika / Thiruvarur)

**Birth:** 26-DEC-1974 09:20 · Thiruvarur  
**Event (screenshot):** 06-JUL-2026 15:38:43  

| Field | Value |
|-------|--------|
| AB period | **12-JUN-2026 09:19:29** → **16-JUL-2026 04:58:59** |
| AB longitude | **02s 21° 31′ 24″** (Mithuna) |
| AB nakshatra | Punarpoosam, **pada 1** |
| ALP longitude (same screen) | **02s 26° 51′ 57″** |
| ALP nakshatra | Punarpoosam, **pada 3** |

**Note:** Golden JSON ALP nakshatra period start = **12-JUN-2026 09:19:29** — matches AB period **start** in screenshot.

**AB period duration (counted):** ~**33 days 19 hours** ≈ **33.75 days**.

---

## Core time rule (user / manual calculation)

### One ALP nakshatra pada ≈ 405 calendar days

In ALP inventor logic, one **nakshatra pada** (3°20′ sidereal arc on the ALP grid) spans about **405 days**.  
Engine codebase also references `nominalPadaDays = 405` as pada span bracket.

### AB subdivides pada into 12 equal slots

```
405 ÷ 12 = 33.75 days per AB slot
```

**Per slot in days + hours:**

```
33.75 = 33 days + 0.75 day
0.75 × 24 hours = 18 hours
→ each AB slot = 33 days 18 hours
```

### Integer decomposition (Tamil manual working)

```
405 ÷ 12 → quotient 33, remainder 9

12 × 33 days     = 396 days
12 × 18 hours    = 216 hours = 9 days
396 + 9          = 405 days total
```

Also: `12 × 33.75 = 405`.

**Meaning:** Full cycle = twelve AB rasi slots of **33.75 days** each = **405 days total**.

---

## 405-day AB cycle — rasi order (user clarification, 6 Jul 2026)

### Anchor rule

When **ALP is in a rasi** (e.g. Mithunam), **wherever ALP started within that rasi’s padas does not matter** for AB cycle boundaries.

AB **always**:

| | Rule |
|---|------|
| **Starts** | At that rasi’s **1st pada** (e.g. Mithuna → **1st pada of Mithuna’s 9-pada band**) |
| **Runs** | Through **12 rashis**, **33.75 days each** |
| **Ends** | At the **previous rasi’s last pada** (e.g. ALP in Mithuna → ends **Rishabam last pada**) |
| **Total** | **405 days** |

### Example when ALP rasi = Mithunam

```
Start:  Mithuna  — 1st pada  (Mrigashiram 3 … band start)
        ↓ 33.75 days
        Kadagam  — full 9-pada band
        ↓ 33.75 days
        Simham, Kanni, Thulam, Vrischikam, Dhanusu, Makaram, Kumbam, Meenam
        ↓ 33.75 days each
End:    Rishabam — last pada (Karthigai 2 … Mirugashiram 2)
        = 12 × 33.75 = 405 days
```

### Each rasi slot = fixed nakshatra band (9 padas = 30°)

| Slot | Rasi | Nakshatra pada range (example names) | Days |
|------|------|--------------------------------------|------|
| 1 | Mithuna | Mirugashiram 3 → Punarpoosam 3 | 33.75 |
| 2 | Kadagam | Punarpoosam 4 → Ayilyam 4 | 33.75 |
| 3–11 | … | (each rasi’s 9-pada strip) | 33.75 each |
| 12 | Rishabam | Karthigai 2 → Mirugashiram 2 | 33.75 |

**Key:** ALP may be at Punarpoosam pada 3 inside Mithuna — AB still labels **“Mithunam”** for the active 33.75-day window, and AB longitude can sit at **pada 1** while ALP is at **pada 3** (screenshot).

### Diagram

```mermaid
flowchart LR
  subgraph ab405 ["405-day AB cycle (ALP in Mithuna example)"]
    S["START<br/>Mithuna 1st pada"]
    M["Mithuna 33.75d"]
    K["Kadagam 33.75d"]
    X["... 9 more rashis ..."]
    E["END<br/>Rishabam last pada"]
    S --> M --> K --> X --> E
  end
```

---

## Relationship to ALP (updated understanding)

| Concept | Understanding |
|---------|----------------|
| **405-day parent window** | One full AB wheel (12 rashis × 33.75 days) |
| **ALP pada position** | Does **not** shift AB cycle start — AB starts at **ALP rasi 1st pada** |
| **AB active rasi** | Whichever of the 12 slots contains event time |
| **AB longitude** | Own point on zodiac (can differ from ALP pada within same rasi box) |
| **ALP nakshatra period start** | Screenshot/golden: **12-JUN-2026** aligns with AB period **start** when Mithuna slot active |

AB is **not** just a UI label — it has its own longitude, nakshatra, pada, and period dates.

---

## Proposed flow (conceptual)

```
Birth Lagna (anchor)
    → ALP longitude @ event → ALP rasi (e.g. Mithunam)
    → Fix AB 405-day cycle:
         start = ALP rasi 1st pada
         end   = previous rasi last pada (12 slots × 33.75d)
    → Find which 33.75-day rasi slot contains event time
    → Compute AB longitude (linear 0°→30° over 33.75 days per slot)
    → Display AB rasi, period dates, chart marker, table row
```

**Time mapping:** Use **linear vikalai clock** (48m 42s per 1″) for slot boundaries once AB longitude rule is confirmed.

---

## Golden JSON reference values (validation only — not for `lib/`)


From `thiruvarur_golden.json` at birth-table reference:

| Point | Longitude |
|-------|-----------|
| **ab** | 02s 17° 44′ 25″ |
| **alpAtEvent** | 02s 26° 49′ 51″ |
| **arp** | 03s 00° 26′ 37″ |

ALP nakshatra period (event): **12-JUN-2026 09:19:29** → 23-JUL-2027 …

---

## AB longitude formula (confirmed from screenshots, 6 Jul 2026)

Within the active 33.75-day rasi slot:

```
progress = (eventTime − slotStart) / 33.75 days   // 0.0 → 1.0
abDegreeInSign = progress × 30°
abLongitude = activeRashiIndex × 30° + abDegreeInSign
```

- **Slot start:** AB = `00°00′00″` in that rasi (e.g. Mithuna → Mrigashiram pada 3).
- **Parent wheel anchor:** ALP nakshatra pada period start (`AlpTimeWindow.startTime`).
- **Slot 0 rasi:** ALP rashi at pada epoch start.

Validated: Thiruvarur — 12-JUN (0°), 02-JUL (~17°44′), 06-JUL (~21°31′).

---

## Open questions for founder

1. ~~**AB longitude formula**~~ — **Confirmed** (linear 30° / 33.75d per slot).
2. **Rasi order** — Always forward from ALP rasi for 12 steps, ending at previous rasi? Fixed zodiac order?
3. **Slots 3–11 nakshatra bands** — Confirm exact pada ranges for Simham, Kanni, etc.
4. ~~**405-day anchor**~~ — Tied to ALP nakshatra pada period start (12-JUN-2026 in golden).
5. **ARP tab** — Same 405÷12 / 12-rasi wheel or different?
6. **AB vs golden `ab` field** — Birth-table AB vs event-time AB: same engine?

---

## Implementation (lib/)

| Piece | Location |
|-------|----------|
| Engine | `packages/alp_engine/lib/src/services/alp_ab_engine.dart` |
| Model | `packages/alp_engine/lib/src/models/alp_ab_result.dart` |
| Provider | `apps/mobile_app/.../providers/horoscope_ab_provider.dart` |
| Tab UI | `apps/mobile_app/.../screens/horoscope_ab_tab.dart` |
| Tests | `packages/alp_engine/test/alp_ab_engine_test.dart` |

---

## Do NOT (until confirmed)

- Hardcode screenshot longitudes in `lib/`
- Implement AB tab in production without founder sign-off on open questions
- Assume AB = ALP minus fixed degrees without documentation

---

## Related docs

- `docs/OLD_APP_PARITY.md` — engine parity plan
- `docs/reference/thiruvarur_golden.json` — golden numbers
- `AlpLinearBoundaryTimeEngine` — linear 48m42s/″ clock for ALP pada boundaries (wired in app Jun 2026)

---

*Update this file when founder confirms or corrects AB rules.*
