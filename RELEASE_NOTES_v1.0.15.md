# ALP Astrology — Release Notes v1.0.15 (Build 17)
**Release Date:** November 1, 2026  
**Artifact:** `app-release.aab` (75.9 MB, Production Keystore Signed)  
**Target:** Google Play Console Production Track  

---

## 📱 Google Play Console Release Notes (Ready to Copy-Paste)

### Language: English (en-US)
```text
What's new in v1.0.15:
• Fixed offline birth city search: Instant search across 33,700+ worldwide cities with zero latency.
• Upgraded License System to 3.4.0 with lifetime activation and dedicated 90-day training class access pass.
• Enhanced Purchase Screen: Added Basic Version Lifetime, 3M/6M/1Y live subscription tiers matching traditional offerings.
• Performance optimizations, faster database startup, and stability improvements across all devices.
```

### Language: Tamil (ta-IN)
```text
பதிப்பு 1.0.15-ல் புதியவை:
• பிறந்த ஊர் தேடல் பிழை சரிசெய்யப்பட்டது: 33,700+ உலகளாவிய நகரங்களை உடனடியாக (Offline) தேடும் வசதி.
• லைசென்ஸ் சிஸ்டம் 3.4.0-க்கு மேம்படுத்தப்பட்டது: வாழ்நாள் அன்லாக் மற்றும் 90 நாட்கள் பயிற்சி வகுப்பு அணுகல்.
• புதிய பர்ச்சேஸ் பக்கம்: அடிப்படை வாழ்நாள் பதிப்பு மற்றும் 3M/6M/1Y நேரடி வகுப்பு சந்தா தேர்வுகள்.
• செயல்திறன் மேம்பாடுகள், அதிவேக தொடக்கம் மற்றும் பிழை திருத்தங்கள்.
```

---

## 🛠️ Detailed Technical Changelog (v1.0.15+17)

### 1. Location & Offline Birth City Search
- **Multi-Candidate Asset Path Resolution**: Enhanced `AlpAssets.loadString()` and `resolveAsset()` to dynamically check root monorepo, direct package, and normalized paths (`locations_seed.jsonl` & `location_index_v1.json`).
- **Bundled Index Inclusion**: Added `location_index_v1.json` to the root `pubspec.yaml` assets manifest.
- **Zero-Latency In-Memory Fallback**: Added `LocationSeeder.inMemoryPlaces` to enable immediate prefix search even during asynchronous database transactions.
- **Eager App Preload**: Initialized `ref.watch(locationStartupProvider)` at app boot / splash screen.
- **Resilient Retry UI**: Added user-friendly retry button with debug diagnostics in `LocationPickerSection`.

### 2. Licensing & Unlock Security (v3.4.0)
- **License Version Upgrade**: Default license version bumped from `2.4.0` to `3.4.0` across mobile and admin applications.
- **Format Standard**: Keys follow format `3.4.0::<FEATURE>:<HWID_HASH>:<CHECKSUM>`.
- **Training Video Security**: Dedicated 90-day training access pass (`3.4.0::ALP3TBsc3:...`) with dynamic expiration badge.
- **Basic Software Expiration**: Upgraded Basic software license to Lifetime access.

### 3. Purchase Experience Alignment
- **Plan Hierarchy**:
  - `Basic Version (Rs 2349)` — Full Lifetime Software Access
  - `3 months Subscription (Rs 1500)` — Advanced Version (Live Class)
  - `6 months Subscription (Rs 2500)` — Advanced Version (Live Class)
  - `1 year Subscription (Rs 4500)` — Advanced Version (Live Class)
  - `Advanced Version (Rs 7500)`
  - `Superior Version` — Coming Soon
- **Styling**: Elevated with ALP luxury styling, warm gold accents, and live price/contact details.

### 4. Admin Application Overhaul
- **Light Theme**: Replaced heavy dark theme with elegant light theme featuring Amethyst Purple accents, cream cards, and high-contrast typography.
- **Simplified Generator UI**: Streamlined unlock generator focusing on Lifetime Basic and 90-Day Training passes.

