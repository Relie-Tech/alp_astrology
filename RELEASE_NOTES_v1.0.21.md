# ALP Astrology — Release Notes v1.0.21 (Build 22)
**Release Date:** November 27, 2026  
**Artifact:** `app-release.aab` (`app-release-v1.0.21.aab`)  
**Target:** Google Play Console Production Track & Internal Testing  

---

## 📱 Google Play Console Release Notes (Ready to Copy-Paste)

### Language: English (en-US)
```text
What's new in v1.0.21:
• Enhanced Birth Form UI: Compact, professional layout optimized for all screen sizes.
• Flexible Time of Birth: Entering seconds is now optional with seamless default precision.
• Polished Visual Design: Flush alignment and clean vector icons for gender selection.
• Performance & Stability: Refined Tamil astrological label formatting and overall app stability.
```

### Language: Tamil (ta-IN)
```text
பதிப்பு 1.0.21-ல் புதியவை:
• மேம்படுத்தப்பட்ட பிறப்பு விவரப் படிவம்: அனைத்து திரை அளவுகளுக்கும் ஏற்ற நேர்த்தியான, கச்சிதமான வடிவமைப்பு.
• நெகிழ்வான பிறந்த நேரம்: விநாடிகள் விருப்பத்திற்கு ஏற்ப உள்ளிடும் வசதி (கொடுக்காவிட்டாலும் துல்லியமாக இயங்கும்).
• நேர்த்தியான தோற்றம்: அனைத்து உள்ளீடுகளுக்கும் சீரான அலைன்மென்ட் மற்றும் தெளிவான வெக்டர் ஐகான்கள்.
• செயல்திறன் & நிலைத்தன்மை: தசா-புக்தி லேபிள்களின் மேம்படுத்தப்பட்ட சுருக்க வடிவமைப்பு.
```

---

## 🛠️ Detailed Technical Changelog (v1.0.21+22)

### 1. Horoscope Birth Form Redesign & Optional Seconds
- **Time Parsing Engine (`birth_datetime_input.dart`):**
  - Updated `parseBirthTime` to make `secondText` optional (gracefully defaults to `0` when empty/omitted).
- **Form Widgets & Input Alignment (`alp_form_widgets.dart` & `alp_birth_date_input.dart`):**
  - Removed floating naked external calendar icon in compact mode; `[ DD ] / [ MM ] / [ YYYY ]` starts flush at the left margin to match Name, Time, and Gender fields.
  - Adjusted compact form tokens (`fieldMinH: 40`, `fieldGap: 10`, `cardPad: 12`).
  - Replaced browser emoji glyphs (`♂`, `♀`) with Material vector icons (`Icons.male_rounded`, `Icons.female_rounded`).
- **Label Cleanliness (`horoscope_birth_form_page.dart`, `birth_details_page.dart`):**
  - Removed `(விநாடி விருப்பம்)` / `(Sec optional)` label clutter, returning to clean "பிறந்த நேரம்" / "Time of Birth".

### 2. Dasha Label Mapping Cleanup
- **Label Mapper (`DashaLabelMapper`):**
  - Removed obsolete `_lordSuffixByLord` and `_lordSuffix` references.
  - Standardized clean Tamil dasha hierarchy display labels.
