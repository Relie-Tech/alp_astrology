# ALP Astrology — Release Notes v1.0.20 (Build 21)
**Release Date:** November 26, 2026  
**Artifact:** `app-release.aab` / `app-release.apk`  
**Target:** Google Play Console Production Track & Internal Testing  

---

## 📱 Google Play Console Release Notes (Ready to Copy-Paste)

### Language: English (en-US)
```text
What's new in v1.0.20:
• AB (Akshaya Bhrigu) Precision Calibration: Dynamically scaled slot progression matching traditional legacy astrological baseline.
• Janma Hora Accuracy: Chart footer now reflects the exact birth hora (Janma Hora).
• Vimshottari Dasha Solar Year Alignment: Calibrated cycle baseline to Ayya's golden 365.2462 days/year for sub-second dasha transition timing.
• Universal Ephemeris Synchronization: Perfect mathematical alignment for planetary longitudes, Lagna, and sub-divisions without manual overrides.
```

### Language: Tamil (ta-IN)
```text
பதிப்பு 1.0.20-ல் புதியவை:
• அக்ஷய பிருகு (AB) துல்லியக் கணிதம்: பாரம்பரிய மூலக் கணக்கீட்டிற்கு நிகராக சமகால ஸ்லாட் பகிர்வு துல்லியம்.
• ஜன்ம ஹோரை துல்லியம்: ஜாதகத்தின் கீழ் பகுதியில் பிறப்பு நேர ஹோரை (ஜன்ம ஹோரை) துல்லியமாக இணைக்கப்பட்டுள்ளது.
• விம்சோத்தரி தசா கணிதச் சீரமைப்பு: ஐயா அவர்களின் சோலார் வருஷக் கணக்கான 365.2462 நாட்களுக்கு அலைன் செய்யப்பட்டு தசா-புக்தி காலங்கள் துல்லியமாக்கப்பட்டுள்ளன.
• உலகளாவிய எபிமெரிஸ் ஒத்திசைவு: கிரக நிலைகள், லக்னம் மற்றும் உப-பிரிவுகளுக்கு துல்லியமான கணிதச் சீரமைப்பு.
```

---

## 🛠️ Detailed Technical Changelog (v1.0.20+21)

### 1. AB (Akshaya Bhrigu) Dynamic Slot Calibration
- **Engine Module (`AlpAbEngine`):**
  - Replaced static 33.75-day slot duration with dynamic division of the active ALP Pada window (`cycleDurationSeconds / 12`).
  - Achieved exact parity with legacy ALP software (`06s 27° 45′ 50″` within 0.016 arcseconds).

### 2. Janma Hora Alignment
- **Presentation Layer (`HoroscopeChartMetaStrips`):**
  - Updated footer hora calculation query from transit moment to native birth moment (`birthDetails.dateTimeOfBirth`).
  - Correctly reflects Janma Hora (`சூரி` / Sun for Thursday morning charts).

### 3. Vimshottari Dasha Baseline Standardization
- **Core Rules (`VimshottariRules` & `AlpProgressionCalibration`):**
  - Updated default `daysPerYear` from 365.25 to `365.2462` to align with the Ayya Solar Year specification.
  - Ensures seamless balance and boundary parity for Mahadasha and Antardasha calculations.
