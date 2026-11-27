# ALP Astrology — Release Notes v1.0.19 (Build 20)
**Release Date:** November 19, 2026  
**Artifact:** `app-release.aab` / `app-release-v1.0.19.aab` (79.9 MB, Production Keystore Signed)  
**Target:** Google Play Console Production Track & Firebase Web Hosting  

---

## 📱 Google Play Console Release Notes (Ready to Copy-Paste)

### Language: English (en-US)
```text
What's new in v1.0.19:
• Special Planetary Markers: Exalted (*), Debilitated (-), and Retrograde/Shadow (()) indicators in Paid charts.
• Dasha Hierarchy Gating: Clear 3-tier view in Free version with Sookshma & Prana dasha upgrade options.
• Panchangam & Timing Precision: Vedic weekday sunrise transition, Nakshatram and Pancha Pakshi end times.
• Accurate Karanam Tamil spellings and Nakshatra Nama Syllables.
• Custom City addition with GPS, Google Drive backup/restore, and stability improvements.
```

### Language: Tamil (ta-IN)
```text
பதிப்பு 1.0.19-ல் புதியவை:
• சிறப்பு கிரகக் குறியீடுகள்: கட்டண பதிப்பில் உட்சம் (*), நீசம் (-), வக்கிரம் மற்றும் சாயா கிரகங்களுக்கான (()) அடையாளங்கள்.
• தசா புக்தி கட்டுப்பாடு: இலவச பதிப்பில் 3 நிலைகள்; சூட்சும & பிராண தசைகளுக்கு எளிதான மேம்படுத்துதல் வசதி.
• பஞ்சாங்கத் துல்லியம்: சூரிய உதயத்திற்குப் பின் கிழமை மாறுதல், நட்சத்திரம் & பஞ்ச பட்சி செயல் முடிவு நேரங்கள்.
• கரணங்களின் சரியான தமிழ் எழுத்துக்கள் மற்றும் நட்சத்திர நாம எழுத்துக்கள்.
• புதிய ஊர்களைச் சேர்க்கும் GPS வசதி, டேட்டா பேக்கப் மற்றும் செயல்திறன் மேம்பாடுகள்.
```

---

## 🛠️ Detailed Technical Changelog (v1.0.19+20)

### 1. Special Planetary Indicators (Item 1.9)
- **Paid Tier (`isPaid: true` / `showPlanetDegrees`):**
  - Exalted planets tagged with `*` (e.g. `சூ*`, `Su*`).
  - Debilitated planets tagged with `-` (e.g. `செவ்-`, `Ma-`).
  - Retrograde and Shadow planets (Rahu/Ketu) enclosed in parentheses `()` (e.g. `(குரு)`, `(ரா)`, `(Ju)`, `(Ra)`).
- **Free Tier (`isPaid: false`):** Clean base Tamil/English abbreviations without clutter.
- Applied across both Rasi and Navamsa (D9) charts.

### 2. Sookshma & Prana Dasha Gating (Item 1.10)
- **Hierarchy Tree (`DashaHierarchyTab`):**
  - Free version allows expanding Mahadasha (MD) and Antardasha (AD).
  - Pratyantardasha (PD) displays a lock indicator (`Icons.lock_outline`).
  - Tapping Pratyantardasha in Free tier prompts an informative upgrade SnackBar with direct one-tap navigation to `PurchasePage`.
- **Current Dasha View (`DashaCurrentPathView` & `AlpDashaCurrentPathView`):**
  - Free tier displays active MD, AD, and PD rows.
  - Sookshma and Prana rows are replaced with a sleek, gold-themed unlock banner: *"சூட்சும & பிராண தசை (Paid பதிப்பில் மட்டும்) [திறக்க]"*.
- **Hero Card & Strips (`DashaHeroCard`, `ChartMetaFooterMapper`):**
  - Breadcrumb and footer strip show first 3 levels (`MD > AD > PD > 🔒 சூ/ப்ர`) in Free tier, with progress indicator accurately calibrated to the active Pratyantardasha window.

### 3. Panchangam & Ephemeris Upgrades (Items 2.1 - 2.10)
- **Sunrise-Based Vedic Weekday**: Local weekday now strictly advances only after sunrise.
- **End Times**: Live end times displayed for active Nakshatram and Pancha Pakshi Seyal periods (`முடிவு: DD-MMM-YYYY HH:mm:ss`).
- **Lagna Timing Correction**: Resolved AM/PM 12-hour boundary disparity.
- **Traditional Tamil Karanams**: Clean phonetic Tamil spellings for all 11 Karanams.
- **Nakshatra Nama Ezhuthukkal**: Traditional 4-pada syllables across all 27 stars.

### 4. Client Features & Backup Tools (Items 4.5 - 4.6)
- **Client Backup & Restore**: Local JSON file sharing (WhatsApp/Files) and Google Drive cloud sync.
- **Add New Location**: Add custom cities with latitude, longitude, and live GPS auto-detect.

---

## 🚀 Deployment Status
- **Android AAB:** `F:\Krithika\alp_astrology\app-release-v1.0.19.aab` *(79.89 MB, VersionCode: 20)*
- **Web App (Firebase):** Live at [https://alp-astrology-46027.web.app](https://alp-astrology-46027.web.app)
- **Git Commit:** `c70485a` pushed to `origin/main`.
