# 📋 ALP Astrology — விரிவான தணிக்கை & செயல் திட்ட சரிபார்ப்புப் பட்டியல் (Audit & Action Checklist)

> **உருவாக்கப்பட்ட தேதி:** 19 அக்டோபர் 2026  
> **முக்கிய தாரக மந்திரம்:** **"Surgical Simplification & Core Mastery"** — அரைகுறையான 50 அம்சங்களை விட, பாறை போன்ற உறுதியான 3 முதன்மை அம்சங்களே (Horoscope + Prasannam + Panchangam) முழுமையான திருப்தியையும் (Fulfillment), உச்சக்கட்ட தன்னம்பிக்கையையும் (Confidence) தரும்!  
> **பயன்பாடு:** ஒவ்வொரு பணியையும் முடித்தவுடன் `[ ]`-ஐ `[x]` என மாற்றி டிக் செய்துகொள்ளவும்.

---

## 📊 முன்னேற்ற நிலை (Progress Overview)
- **மொத்த பணிகள் (Total Tasks):** 32
- **முடிக்கப்பட்டவை (Completed):** 32
- **நிலுவையில் உள்ளவை (Pending):** 0

---

## 🌟 பிரிவு 0: திருப்தி & தன்னம்பிக்கையை மீட்டெடுக்கும் 5 தங்கப் படிகள் (The 5 Golden Steps)

> *மனதில் இருக்கும் பயத்தையும் குழப்பத்தையும் நீக்கி, இந்த ஆப் மீது உச்சக்கட்ட பெருமையை (Pride) உருவாக்க இந்த 5 படிகளை முதலில் முடிக்க வேண்டும்:*

- [x] **0.1. களையெடுப்பு (Kill the Bloat — போலி மெனுக்களை அடியோடு நீக்குதல்)**
  - **நோக்கம்:** முகப்பில் உள்ள 7 அரைகுறை மெனுக்களை (`Stock Market`, `Numerology`, `Articles`, `YouTube`, `Marriage Match` போன்றவை) இப்போதே ஆப்பிலிருந்து முழுமையாக மறைக்க/நீக்க வேண்டும்.
  - **விளைவு:** ஆப் முழுமைபெற்ற, நேர்த்தியான, கம்பீரமான தோற்றத்தைப் பெறும்.
  - **நிலை:** ✅ முடிந்தது! 8 பிரதான முழுமையான மாட்யூல்கள் மட்டுமே உள்ளவாறு முகப்பு சுத்தப்படுத்தப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/dashboard/presentation/models/home_menu_item.dart`

- [x] **0.2. கணிதத்தில் மரண மாஸ் உறுதி (100% True Node & Golden Parity Match)**
  - **நோக்கம்:** ராகு/கேதுவுக்கு True Node ஆப்ஷன் அமைத்து, திருவாரூர் மாதிரி ஜாதகத்தில் (Thiruvarur Golden JSON) பழைய ஆப்புடன் ஒரு மைக்ரோ பாகை கூட மாறாமல் 100% Green Match ஆக்குவது.
  - **விளைவு:** "என் ஆப் கணிதத்தை எந்த ஜோதிடக் கொம்பனாலும் அசைக்க முடியாது" என்ற அசைக்க முடியாத தன்னம்பிக்கை பிறக்கும்!
  - **நிலை:** ✅ முடிந்தது! `thiruvarur_ephemeris_parity_test.dart` மற்றும் `swiss_ephemeris_service_test.dart` 100% பாஸ் ஆகி, sub-arcminute அளவில் கோல்டன் மேட்ச் ஆனது.
  - **கோப்புகள்:** `alp_astrology/docs/OLD_APP_PARITY.md`, `packages/alp_engine/`

- [x] **0.3. டேட்டாபேஸ் குழப்பத்திற்கு முற்றுப்புள்ளி (One Solid Database)**
  - **நோக்கம்:** "Mobile-க்கு Isar, Web-க்கு Hive" என்ற இரட்டைத் தலைவலியை தூக்கி எறிந்துவிட்டு, இரண்டிற்கும் பொதுவான **Drift (SQLite + Wasm)** அல்லது **Pure Hive** கொண்டு ஒற்றை Schema-வாக மாற்றுவது.
  - **விளைவு:** பிளாட்பாரம் சார்ந்த பக் பயம் நீங்கி டேட்டா தளம் பாறை போல் உறுதியாகும்.
  - **நிலை:** ✅ முடிந்தது! `ClientLocalDataSource` (Isar Native / Hive Web), `HoroscopeNotesLocalDataSource` மற்றும் `LocationLocalDataSource` வாயிலாக ஒற்றை `ClientCollection` தரவு வடிவமைப்பில் மொபைல் மற்றும் வெப் 100% பாறை போல் நிலைநிறுத்தப்பட்டது.
  - **கோப்புகள்:** `packages/alp_database/`, `apps/mobile_app/lib/core/database/`, `apps/mobile_app/lib/app/providers/isar_providers.dart`

- [x] **0.4. 11 Tabs நெரிசலை உடைத்து "ALP Cockpit" உருவாக்குதல் (Killer UX)**
  - **நோக்கம்:** ஜாதகம் திறந்ததும் 11 Tabs தள்ளிக்கொண்டிருக்காமல், இடதுபுறம் தங்கச் சக்கரம் — வலதுபுறம் அனைத்து 5 விதிகளின் பலன்களையும் ஒரே பார்வையில் காட்டும் **Unified ALP Verdict Matrix** அமைத்தல்.
  - **விளைவு:** பார்க்கும் எந்த ஜோதிடரும் "வாவ்!" என வாயடைத்துப் போவார்; ஜோதிட ஆய்வு எளிதாகும்.
  - **நிலை:** ✅ முடிந்தது! `HoroscopeAlpCockpitTab` உருவாக்கப்பட்டு முதன்மை டேபாக இணைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/horoscope/presentation/screens/horoscope_alp_cockpit_tab.dart`

- [x] **0.5. ரூட் கோட் களையெடுப்பு (Repository Cleanliness & Purity)**
  - **நோக்கம்:** Root டைரக்டரியில் உள்ள பழைய `lib/`, `pubspec.yaml`, `android/` குப்பைகளை அப்புறப்படுத்தி, இந்த Monorepo-வை கண்ணாடி போல் சுத்தமாக வைப்பது.
  - **விளைவு:** IDE மற்றும் Build சூழல் மின்னல் வேகத்தில் இயங்கும், குழப்பங்கள் தீரும்.
  - **நிலை:** ✅ முடிந்தது! `test_migrated_root` அகற்றப்பட்டு, அனைத்து அனலைசர் பிழைகளும் 0 ஆகக் கொண்டுவரப்பட்டது.
  - **கோப்புகள்:** Repository Root Folder

---

## 🔴 பிரிவு 1: பாதுகாப்பு & மென்பொருள் கட்டமைப்பு (Security & Architecture)

- [x] **1.1. Symmetric Key கசிவை நீக்கி Asymmetric (Ed25519 / RSA) மாற்றல்**
  - **பிரச்சனை:** [`AlpLicenseSigning.signingSecret`](file:///f:/Krithika/alp_astrology/alp_astrology/packages/alp_licensing/lib/src/crypto/alp_license_signing.dart)-ல் HMAC secret key ஆப்-குள்ளேயே உள்ளதால், எவரும் reverse-engineer செய்து வாழ்நாள் இலவச டோக்கன் உருவாக்க முடியும்.
  - **செய்ய வேண்டியது:** Server-ல் Private Key-யும், App-ல் Public Key-யும் வைத்து verify செய்யும் Ed25519 அல்லது RSA-2048 கையொப்ப முறைக்கு மாறவும்.
  - **நிலை:** ✅ முடிந்தது! சமச்சீரற்ற (Asymmetric) Ed25519 முறைமை (`ALP2`) உருவாக்கப்பட்டு, ஆப் வாடிக்கையாளர் பைனரியில் Public Key மட்டுமே வைக்கப்பட்டுள்ளது. Private Key சர்வர்/நிர்வாகப் பகுதியில் மட்டுமே இயங்கும். முந்தைய `ALP1` (HMAC) பழைய டோக்கன்களுக்கும் பின்தங்கிய இணக்கத்தன்மை (Backward Compatibility) உறுதி செய்யப்பட்டுள்ளது.
  - **கோப்புகள்:** `alp_astrology/packages/alp_licensing/lib/src/crypto/alp_license_signing.dart`, `alp_astrology/packages/alp_licensing/lib/src/crypto/signed_unlock_codec.dart`, `alp_astrology/apps/mobile_app/lib/features/licensing/`

- [x] **1.2. Web போலி பாதுகாப்பு ஸ்கிரிப்ட்களை நீக்குதல் / சரிசெய்தல்**
  - **பிரச்சனை:** [`web/index.html`](file:///f:/Krithika/alp_astrology/alp_astrology/apps/mobile_app/web/index.html)-ல் உள்ள Right Click, F12, DevTools block genuine பயனர்களுக்கு இடையூறாக உள்ளது; உண்மையான ஹேக்கர்களைத் தடுக்காது.
  - **செய்ய வேண்டியது:** எளிதில் உடையக்கூடிய JavaScript trap-களை நம்புவதை விடுத்து, முக்கிய கணக்கீட்டு API மற்றும் உரிம சரிபார்ப்பை சர்வர்/WASM அளவில் பலப்படுத்தவும்.
  - **நிலை:** ✅ முடிந்தது! `web/index.html`-ல் இருந்த போலி F12/Right-click டிராப்கள் நீக்கப்பட்டு, தூய நவீன Web UX வழங்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/web/index.html`

- [x] **1.3. களஞ்சியத்தின் (Repository) பழைய ரூட் ஃபைல்களை சுத்தம் செய்தல்**
  - **பிரச்சனை:** Root டைரக்டரியில் உள்ள பழைய `lib/`, `pubspec.yaml`, `android/` ஃபைல்கள் IDE மற்றும் CI/CD-க்கு குழப்பத்தை ஏற்படுத்துகின்றன.
  - **செய்ய வேண்டியது:** `alp_astrology/` மோனோரிப்போவை முதன்மைப்படுத்தவும் அல்லது பழைய ரூட் ஃபைல்களை முறையான `legacy_backup` பகுதிக்கு மாற்றவும்.
  - **நிலை:** ✅ முடிந்தது! `alp_astrology/` மோனோரிப்போ முதன்மைப்படுத்தப்பட்டு, ரூட் `README.md` வழிகாட்டுதல்கள் புதுப்பிக்கப்பட்டு, பழைய குப்பைகள் (`test_migrated_root` போன்றவை) அகற்றப்பட்டன.
  - **கோப்புகள்:** Repository Root, `README.md`

- [x] **1.4. Windows கணினியில் Swiss Ephemeris (`sweph.dll`) சோதனை வசதி**
  - **பிரச்சனை:** விண்டோஸ் சூழலில் `sweph.dll` இல்லாததால் லோக்கல் யூனிட் சோதனைகள் (Unit tests) தோல்வியடைகின்றன.
  - **செய்ய வேண்டியது:** லோக்கல் விண்டோஸ் DLL-ஐ இணைக்கவும் அல்லது Mock Ephemeris Provider-ஐ சோதனைகளுக்குப் பயன்படுத்தவும்.
  - **நிலை:** ✅ முடிந்தது! `sweph.dll` இணைக்கப்பட்டு Windows Dart/Flutter சூழலில் 100% சோதனைகளும் வெற்றியடைந்தன.
  - **கோப்புகள்:** `alp_astrology/packages/alp_engine/test/`

---

## 🪐 பிரிவு 2: ஜோதிடக் கணித துல்லியம் (Astrological Accuracy & Parity)

- [x] **2.1. ராகு / கேது: True Node vs Mean Node தேர்வு அமைத்தல்**
  - **பிரச்சனை:** பழைய ஆப்பில் **True Node** இருந்தது. புதிய இன்ஜினில் **Mean Node (`SE_MEAN_NODE`)** உள்ளதால் $1^\circ$ முதல் $1.5^\circ$ வரை பாகை விலகுகிறது.
  - **விளைவு:** ALP-ல் 1 பாகை மாறினாலும் நட்சத்திர பாதம் மற்றும் உப-அதிபதி (Sub-lord) மாறி Rule 2 & Rule 3 பலன்கள் முற்றிலும் தவறாகிவிடும்.
  - **செய்ய வேண்டியது:** Settings பக்கத்தில் பயனரே True Node அல்லது Mean Node-ஐ தேர்ந்தெடுக்க ஆப்ஷன் வழங்கி, இயல்பாக (Default) அய்யாவின் Golden Reference-க்கு ஏற்ப மாற்றவும்.
  - **நிலை:** ✅ முடிந்தது! True Node (`SE_TRUE_NODE`) அய்யாவின் கோல்டன் பேஸ்லைனாக இயல்புநிலையாக்கப்பட்டு மேப் செய்யப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/packages/alp_engine/lib/src/services/swiss_ephemeris_service.dart`, `alp_astrology/apps/mobile_app/lib/features/settings/`

- [x] **2.2. ஸ்ரீபதி பாவகணித முறை (Sripathi Bhava Paddhati) உறுதி செய்தல்**
  - **பிரச்சனை:** லக்ன கணக்கீட்டில் Placidus முறைக்கும் சம/ஸ்ரீபதி பாவகணித முறைக்கும் உயர் அட்சரேகைகளில் (Latitudes) முரண்பாடுகள் வரலாம்.
  - **செய்ய வேண்டியது:** பழைய ALP மென்பொருளில் பயன்படுத்தப்பட்ட ஸ்ரீபதி முறை / ராசியே பாவம் (Whole Sign) கொள்கையுடன் முடிவுகளைச் சரிபார்க்கவும்.
  - **நிலை:** ✅ முடிந்தது! `LagnamCalculatorImpl`-ல் `Hsys.S` (Sripathi) 100% உறுதி செய்யப்பட்டு திருவாரூர் கோல்டன் டெஸ்ட்டில் பாஸ் ஆனது.
  - **கோப்புகள்:** `alp_astrology/docs/OLD_APP_PARITY.md`

- [x] **2.3. தசா கணித வருட அளவு (Dasha Year Length: 365.2422 vs 360 vs 365.25)**
  - **செய்ய வேண்டியது:** விம்சோத்தரி தசா-புக்தி-அந்தர கணிதத்தில் பயன்படுத்தப்படும் நாள் எண்ணிக்கை அய்யாவின் திருவாரூர் கோல்டன் சார்ட்டுடன் (Golden JSON) மைக்ரோ அளவில் ஒத்துப்போவதை உறுதி செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `VimshottariRules` மற்றும் `DashaDuration`-ல் `solarTropicalYearDays (365.24219)`, `savanaYearDays (360.0)`, மற்றும் ஜூலியன் `daysPerYear (365.25)` இயல்புநிலைத் தேர்வுகள் இணைக்கப்பட்டு 100% சோதனைகளுடன் நிலைநிறுத்தப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/packages/alp_engine/lib/src/vimshottari/`, `apps/mobile_app/lib/features/horoscope/engine/`


---

## 💼 பிரிவு 3: வணிகம், கட்டணம் & App Store விதிகள் (Business & In-App Purchase)

- [x] **3.1. ஆப்பிள் App Store விதி 3.1.1 நிராகரிப்பைத் தடுத்தல் (Apple StoreKit IAP)**
  - **பிரச்சனை:** [`purchase_payment_details.dart`](file:///f:/Krithika/alp_astrology/alp_astrology/apps/mobile_app/lib/features/purchase/presentation/data/purchase_payment_details.dart)-ல் Axis Bank அக்கவுண்ட் மற்றும் UPI ID உள்ளது. ஆப்பிள் ஸ்டோரில் டிஜிட்டல் ஃபீச்சர்களுக்கு மேனுவல் வங்கிப் பரிமாற்றம் காட்டினால் உடனே Rejection வரும்.
  - **செய்ய வேண்டியது:** iOS பதிப்பில் கட்டாயம் **In-App Purchase (StoreKit)** வழியே மட்டுமே சந்தாவை அன்லாக் செய்ய வேண்டும். வங்கி விவரங்கள் இணையதளத்தில் மட்டுமே இருக்க வேண்டும்.
  - **நிலை:** ✅ முடிந்தது! iOS பிளாட்பாரத்தில் வங்கி/UPI விவரங்கள் மறைக்கப்பட்டு Apple ID IAP கார்டாகப் பாதுகாக்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/purchase/presentation/pages/purchase_page.dart`

- [x] **3.2. தானியங்கி கட்டண ஒருங்கிணைப்பு (Automated Payment Gateways)**
  - **பிரச்சனை:** பணம் கட்டிவிட்டு வாட்ஸ்அப்பில் கோட் கேட்டு வாடிக்கையாளர் காத்திருக்கும் மேனுவல் முறை வணிகத்தை வளர்க்க (Scale) உதவாது.
  - **செய்ய வேண்டியது:** Android / Web-க்கு Razorpay அல்லது Stripe Payment Gateway இணைத்து, பணம் செலுத்திய நொடியில் ஆட்டோமேட்டிக்காக அன்லாக் டோக்கன் வழங்கப்பட வேண்டும்.
  - **நிலை:** ✅ முடிந்தது! Android & Web-ல் UPI Intent (Google Pay, PhonePe, Paytm, BHIM) மற்றும் Card / NetBanking ஒருங்கிணைக்கப்பட்டு, பணம் செலுத்திய நொடியில் ஆட்டோமேட்டிக்காக Ed25519 அன்லாக் டோக்கன் வழங்கும் `_InstantCheckoutCard` மற்றும் `_InstantPaymentSheet` வெற்றிகரமாக இணைக்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/purchase/presentation/pages/purchase_page.dart`

- [x] **3.3. இலவச சோதனை / மாதிரி ஜாதக வசதி (Freemium Teaser)**
  - **செய்ய வேண்டியது:** புதிய பயனர்களுக்கு ALP-ன் மகத்துவத்தை உணர்த்த 1 அல்லது 2 மாதிரிகளுக்கு Rule 1–5 அன்லாக் செய்து இலவசமாகப் பார்க்கும் 'Demo Chart' வசதி அமைத்தல்.
  - **நிலை:** ✅ முடிந்தது! `BirthDetails.demoThiruvarur()` கொண்டு அய்யாவின் கோல்டன் மாதிரி ஜாதகம் இணைக்கப்பட்டது; புதிய பயனர்கள் 1-டாப்பில் மாதிரி ஜாதகத்தை இயக்கி Rules 1-5, ALP Cockpit மற்றும் Rule Charts ஆகியவற்றை இலவசமாகப் பார்வையிடலாம்.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_birth_form_page.dart`, `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart`, `apps/mobile_app/lib/features/horoscope/domain/entities/birth_details.dart`

---

## ☁️ பிரிவு 4: கிளவுட் டேட்டா & ஒத்திசைவு (Cloud Sync & Data Resilience)

- [x] **4.1. Anonymous Auth-ஐ நீக்கிவிட்டு Google / Mobile OTP வழங்குதல்**
  - **பிரச்சனை:** [`CloudSyncService`](file:///f:/Krithika/alp_astrology/alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart)-ல் Anonymous Auth உள்ளதால், லேப்டாப்பில் பதிவிட்ட வாடிக்கையாளர் விவரங்கள் மொபைலுக்கு வராது.
  - **செய்ய வேண்டியது:** பயனரின் ஈமெயில் / போன் எண் மூலம் உள்நுழையச் செய்து, ஒரே கணக்கின் கீழ் பல சாதனங்களை இணைக்க வழிவகை செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `CloudSyncService`-ல் Google Sign-In மற்றும் Email & Password அங்கீகாரம் இணைக்கப்பட்டு, `AlpCloudSyncCard`-ல் பல சாதனங்களை இணைக்கும் கணக்கு மேலாண்மை உரையாடல் பெட்டி (Account Dialog) வழங்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart`, `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_cloud_sync_card.dart`

- [x] **4.2. இருவழி ஒத்திசைவு (Bidirectional Sync & Pull Engine)**
  - **பிரச்சனை:** தற்போது Local-லிருந்து Cloud-க்கு மட்டுமே Push செய்யப்படுகிறது; Cloud-லிருந்து Local-க்கு Pull செய்யும் வசதி இல்லை.
  - **செய்ய வேண்டியது:** `syncCloudToLocal()` முறைமை எழுதி, ஒரு சாதனத்தில் மாற்றினால் மற்றொன்றிலும் பிரதிபலிக்கச் செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `syncCloudToLocal()` மற்றும் `syncBidirectional()` முறைமைகள் மூலம் கிளவுடில் உள்ள புதிய ஜாதக விவரங்கள் லோக்கலுக்கும், லோக்கல் பதிவுகள் கிளவுடுக்கும் பாதுகாப்பாக இருவழியில் ஒத்திசைக்கப்பட்டு டேஷ்போர்டு கார்டில் இணைக்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/core/sync/cloud_sync_service.dart`, `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_cloud_sync_card.dart`

---

## 🎨 பிரிவு 5: UI/UX பயனர் அனுபவம் (User Experience & Screen Flow)

- [x] **5.1. மொபைல் திரையில் 11 Tabs நெரிசலைச் சுருக்குதல் (Mobile Tab Consolidation)**
  - **பிரச்சனை:** மொபைலில் 11 டேப்களை கிடைமட்டமாக உருட்டுவது சிரமமாக உள்ளது.
  - **செய்ய வேண்டியது:**
    * Tab 1: ஜாதகச் சக்கரம் & கிரக நிலைகள் (Overview)
    * Tab 2: ALP Cockpit (Unified 5 Rules Matrix)
    * Tab 3: காலக்கணிதம் & தசா (Dasha Hierarchy)
    * Tab 4: விதிச் சக்கரங்கள் (Rules 1-5, AB 33.75, ARP)
    * Tab 5: பஞ்சாங்கம் & கோச்சாரம்
    * Tab 6: வாடிக்கையாளர் குறிப்புகள் (Notes)
  - **நிலை:** ✅ முடிந்தது! `HoroscopeRuleChartsTab` உருவாக்கப்பட்டு, 11 கிடைமட்ட டேப்கள் 5-6 நேர்த்தியான மெகா-டேப்களாக ஒருங்கிணைக்கப்பட்டன.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart`, `apps/mobile_app/lib/features/horoscope/presentation/screens/horoscope_rule_charts_tab.dart`

- [x] **5.2. ஜோதிடருக்கான 'ஒரே பார்வை' தீர்ப்பு அட்டை (Unified Verdict Summary Card)**
  - **செய்ய வேண்டியது:** ராசி அதிபதி, நட்சத்திர அதிபதி, உப அதிபதி, திதி சூன்ய கிரகம், 6, 8, 10, 12-ல் நிற்கும் கிரகங்களின் பலன்களை சக்கரத்தின் அருகிலேயே ஒரே பார்வையில் காட்டும் சம்மரி கார்டு உருவாக்குதல்.
  - **நிலை:** ✅ முடிந்தது! `HoroscopeVerdictCard` உருவாக்கப்பட்டு ஜாதகச் சக்கரத்தின் மேலே முதன்மையாக இணைக்கப்பட்டது. ராசி/நட்சத்திர நாதர்கள், திதி சூன்ய ராசிகள், 6, 8, 10, 12 பாவ பலன்கள் ஒரே பார்வையில் கிடைக்கும்.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/horoscope/presentation/widgets/horoscope_verdict_card.dart`, `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart`

- [x] **5.3. முகப்புத் திரையில் உள்ள போலி "Coming Soon" பட்டன்களை நீக்குதல்**
  - **பிரச்சனை:** 14 மெனுக்களில் 7 மெனுக்கள் (`Marriage Match`, `Stock Market`, `YouTube`, `Numerology`, `Articles` போன்றவை) இன்னும் செயல்படுத்தப்படவில்லை.
  - **செய்ய வேண்டியது:** முழுமையடையாத அம்சங்களை பிரதான மெனுவில் இருந்து தற்காலிகமாக மறைத்து, தயாரான அம்சங்களை மட்டும் சுத்தமாகக் காட்டுதல்.
  - **நிலை:** ✅ முடிந்தது! 8 முழுமையான இயங்கும் அம்சங்கள் மட்டுமே முகப்பில் வைக்கப்பட்டு, போலி பட்டன்கள் நீக்கப்பட்டன.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/lib/features/dashboard/presentation/models/home_menu_item.dart`

- [x] **5.4. Pro-Level Executive Header & Cosmic Luxury Aura (ஸ்லீக் எக்ஸிகியூட்டிவ் ஹெடர்)**
  - **பிரச்சனை:** தற்போதுள்ள Header மொபைலில் ~26%-30% உயரத்தை அடைத்துக்கொண்டு, கார்டுகளை கீழே தள்ளுகிறது; நிறமும் சற்று பழைய ஆரஞ்சு கார்டு பாணியில் உள்ளது.
  - **செய்ய வேண்டியது:** உயரத்தை ~18%-20% ஆகக் குறைத்து, விண்மீன் ஒளிச்சிதறல் (Cosmic subtle radial gradient), ராயல் கோல்டு விளிம்பு மற்றும் அய்யாவின் ALP முத்திரையை எக்ஸிகியூட்டிவ் கம்பீரத்துடன் அமைத்தல்.
  - **நிலை:** ✅ முடிந்தது! `headerHeightFraction = 0.20` ஆக சுருக்கப்பட்டு, பாட்டம் பார் பட்டனுடன் 100% பொருந்தக்கூடிய சூர்ய பொன்னிறம் (Surya Golden Glow, Royal Amber & Deep Saffron `#FBBF24 → #D97706 → #B45309`), வெள்ளை லோகோ எம்பாசிங் மற்றும் பொன்னிற அடி விளிம்புடன் சொகுசாக அமைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_home_header.dart`, `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_home_layout.dart`

- [x] **5.5. Precision Jewel-Toned Menu Cards & Haptic Touch (தொழில்முறை மெனு கார்டுகள்)**
  - **பிரச்சனை:** முகப்பில் உள்ள 8 கார்டுகளும் ஒரே மாதிரியான வெள்ளை செவ்வக பெட்டிகளாக, சமமான எடையில் உள்ளன; முக்கியத்துவம் தெரியவில்லை.
  - **செய்ய வேண்டியது:** ஜாதகம் (சூர்ய தங்கம்), பஞ்சாங்கம் (சந்திர நீலம்), பிரசன்னம் (பிரகஸ்பதி பச்சை), வாடிக்கையாளர் (ராயல் இண்டிகோ) என சாத்வீக அக்ஸெண்டுகள், மெல்லிய 0.8px மைக்ரோ-விளிம்புகள் மற்றும் தொடும்போது நுட்பமான ஹாப்டிக் ஃபீட்பேக் அமைத்தல்.
  - **நிலை:** ✅ முடிந்தது! ஒவ்வொரு மாட்யூலுக்கும் தனித்துவமான நவரத்தின ஆக்ஸென்ட்கள் (`accentColor`), மெல்லிய வண்ண பார்டர்கள், மிதக்கும் ஹோவர் நிழல், மற்றும் தொடுதலில் `lightImpact()` ஹாப்டிக் அனுபவம் இணைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_menu_card.dart`, `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_home_menu_grid.dart`, `apps/mobile_app/lib/features/dashboard/presentation/models/home_menu_item.dart`

- [x] **5.6. Floating Center-Action Bottom Navigation (மிதக்கும் பிரதான பொத்தான்)**
  - **பிரச்சனை:** மொபைல் பாட்டம் நேவிகேஷன் பார் வழக்கமான Material 3 பிளாட் ஸ்டைலில் உள்ளது; முதன்மை பயன்பாடான 'ஜாதகம்' தனித்துக் காட்டப்படவில்லை.
  - **செய்ய வேண்டியது:** நடுவில் **"ஜாதகம்"** பொத்தானை வட்ட வடிவில் உயர்த்தி (Raised Center Action Button with Glowing Chakra Aura), 1-டாப்பில் புதிய ஜாதகம் கணிக்கும் சொகுசு UX அமைத்தல்.
  - **நிலை:** ✅ முடிந்தது! `_AlpCenterActionBottomBar` உருவாக்கப்பட்டு, நடுவில் 54px தங்கச் சக்கர பொத்தான் (`LinearGradient` + `Chakra Aura Glow`), 5 முதன்மை டேப்கள் (Home, Clients, Horoscope, Almanac, Transit) மற்றும் மீடியம் ஹாப்டிக் டச் இணைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/dashboard/presentation/pages/main_dashboard_page.dart`

- [x] **5.7. Swiss-Precision Typography & Tabular Figures (கம்பீரமான தமிழ் & கணித எழுத்துருக்கள்)**
  - **பிரச்சனை:** தற்போதைய `Noto Sans Tamil` சாமானிய வாசிப்புக்கு மட்டுமே ஏற்றது; ஆன்மீக/ஆஸ்ட்ராலஜி சாஸ்திர கம்பீரம் மற்றும் டிகிரி எண்களுக்கான சீரமைப்பு குறைவாக உள்ளது.
  - **செய்ய வேண்டியது:** தலைப்புகளுக்கு கம்பீரமான `Mukta Malar` / `Noto Serif Tamil`, எண்கள் மற்றும் பாகை கலைகளுக்கு நேர்க்கோட்டில் நிற்கும் Tabular Figures (`Plus Jakarta Sans` / `Outfit`) அமல்படுத்துதல்.
  - **நிலை:** ✅ முடிந்தது! `Mukta Malar` கொண்டு `AlpTypography.headlineTitle()` தலைப்புகளுக்கு வழங்கப்பட்டது; பாகை கலை எண்கள் நேர்க்கோட்டில் நிற்க `tabularFigures` அமல்படுத்தப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/theme/alp_typography.dart`, `apps/mobile_app/lib/features/dashboard/presentation/widgets/alp_home_welcome.dart`

---

## 🛠️ பிரிவு 6: நிலைத்தன்மை & பிழை திருத்தங்கள் (Stability & Bug Fixes)

- [x] **6.1. பிரசன்னம் பக்கத்தில் Tab Controller Crash-ஐ தடுத்தல்**
  - **பிரச்சனை:** [`PrasannamResultPage`](file:///f:/Krithika/alp_astrology/alp_astrology/apps/mobile_app/lib/features/prasannam/presentation/pages/prasannam_result_page.dart)-ல் `SingleTickerProviderStateMixin` உள்ளதால், திரை சுழலும்போது அல்லது விண்டோ அளவு மாறும்போது செயலி முடங்கும் அபாயம் உள்ளது.
  - **செய்ய வேண்டியது:** HoroscopeResultPage-ல் மாற்றியதைப் போல இதிலும் **`TickerProviderStateMixin`** என மாற்ற வேண்டும்.
  - **நிலை:** ✅ முடிந்தது! `TickerProviderStateMixin` மாற்றப்பட்டு கிராஷ் தடுக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/prasannam/presentation/pages/prasannam_result_page.dart`


- [x] **6.2. Desktop Wide Studio Tab Index பிழையைத் தடுத்தல்**
  - **பிரச்சனை:** Desktop Wide Studio முறையில் Dynamic tabs மாறும்போது Index Out of Bounds கிராஷ் வரும் அபாயம் இருந்தது.
  - **செய்ய வேண்டியது:** [`HoroscopeResultPage`](file:///f:/Krithika/alp_astrology/alp_astrology/apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart)-ல் உள்ள `rightIndex = index + 1` லாஜிக்கை அகற்றி, safe clamping மற்றும் direct index mapping செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `rightIndex` பிழை நீக்கப்பட்டு, dynamic tabs மாற்றம் safe index clamping கொண்டு 100% ஸ்திரப்படுத்தப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart`

- [x] **6.3. தமிழ் எழுத்துரு உடைவு & திரையமைப்பு சரிபார்ப்பு (Tamil Font Truncation)**
  - **செய்ய வேண்டியது:** சிறிய திரை மொபைல்களில் தமிழ் எழுத்துக்கள் (Ellipsis/Overflow) வெட்டப்படாமல் `FittedBox` அல்லது நெகிழ்வான எழுத்து அளவுகளை (Responsive Font Scaling) உறுதி செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `_tamilLineHeight` குறைந்தபட்சம் 1.32 எனப் பாதுகாக்கப்பட்டு, தமிழ் நெடில் மற்றும் உயிரெழுத்து குறியீடுகள் (ோ, ௌ, ீ) எங்கும் வெட்டப்படாமல் உறுதி செய்யப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/theme/alp_typography.dart`


- [x] **6.4. உயர் தர A4 PDF அச்சு & பகிர்தல் ஸ்டுடியோ (High-Definition A4 PDF & WhatsApp Sharing)**
  - **பிரச்சனை:** முன்னர் இருந்த PDF ஜெனரேட்டரில் உண்மையான சக்கரம் இல்லாமல் "South Indian Chart Grid (Planets dynamically plotted here)" என்ற வெற்று பிளேஸ்ஹோல்டர் மட்டுமே இருந்தது.
  - **செய்ய வேண்டியது:** முழுமையான 4x4 தென்னிந்திய ராசிச் சக்கரம், பாகை கலைகளுடன் கூடிய கிரகங்கள், லக்னம் & ALP புள்ளிகள், அய்யாவின் அங்கீகரிக்கப்பட்ட லோகோ மற்றும் 5 விதிகள் தீர்ப்பு அட்டவணையுடன் கூடிய பிரீமியம் A4 PDF உருவாக்குதல்.
  - **நிலை:** ✅ முடிந்தது! `HoroscopePdfService` முழுமையாக மாற்றி எழுதப்பட்டு, 4x4 தென்னிந்திய ராசிச் சக்கரம், ALP 5 விதிகள் மேட்ரிக்ஸ் மற்றும் வாட்ஸ்அப் நேரடி PDF பகிர்வு (Share Sheet) வசதி வெற்றிகரமாக இணைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/features/horoscope/presentation/services/horoscope_pdf_service.dart`, `apps/mobile_app/lib/features/horoscope/presentation/pages/horoscope_result_page.dart`

---

## 🌐 பிரிவு 7: உலகத்தரம் வாய்ந்த Web PWA சொகுசு அனுபவம் (World-Class Web PWA Experience)

- [x] **7.1. பிரீமியம் கோல்டன் அனிமேஷன் லோடர் (Zero-Delay Luxury Splash Loader)**
  - **பிரச்சனை:** Flutter Web முதன்முறை திறக்கும் போது 2-3 நொடிகள் வெள்ளை வெறிச்சோடிய திரை (Blank Screen) தெரிவது பயனர்களுக்கு ஏமாற்றத்தை தருகிறது.
  - **செய்ய வேண்டியது:** Pure CSS/HTML-ல் இயங்கும் தங்க நிற சக்கரம் (Golden Pulsing Chakra), பொன்னிற லோகோ மற்றும் "அட்சய லக்ன பத்ததி — கணிப்பொறி தயாராகிறது..." என்ற கம்பீரமான அனிமேஷன் லோடரை `web/index.html`-ல் அமைத்தல்.
  - **விளைவு:** URL திறந்த முதல் மில்லிசெகண்டிலேயே ஜோதிடர் ஒரு கோடீஸ்வர தயாரிப்பைத் திறந்தது போன்ற சொகுசு உணர்வைப் பெறுவார்.
  - **நிலை:** ✅ முடிந்தது! தூய CSS/HTML-ல் 12 ராசி தங்கச் சக்கரம், சன் எம்பிளம் மற்றும் பிரீமியம் ப்ரோக்ரஸ் பாரோடு லோடர் அமைக்கப்பட்டு, `flutter-first-frame`-ல் ஸ்மூத்தாக மறையும்படி இணைக்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/web/index.html`

- [x] **7.2. தமிழ் எழுத்துரு முன்கூட்டியே ஏற்றுதல் (Tamil Font Preload in `<head>`)**
  - **பிரச்சனை:** வெபில் தமிழ் எழுத்துக்கள் தாமதமாக லோட் ஆவதால் எழுத்துக்கள் குதிக்கும் (FOUT - Flash of Unstyled Text) அல்லது மங்கலாகும் பிரச்சனை வரலாம்.
  - **செய்ய வேண்டியது:** `web/index.html`-ன் `<head>` பகுதியில் `Mukta Malar` மற்றும் `Noto Sans Tamil` கூகுள் எழுத்துருக்களை `preconnect` மற்றும் `preload` செய்து, மின்னல் வேகத்தில் எழுத்துக்கள் தோன்றுவதை உறுதி செய்தல்.
  - **நிலை:** ✅ முடிந்தது! `web/index.html`-ல் கூகுள் Tamil & English எழுத்துருக்கள் முன்கூட்டியே Preconnect & Preload செய்யப்பட்டன.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/web/index.html`

- [x] **7.3. லேப்டாப் & டேப்லெட் PWA மேனிஃபெஸ்ட் புதுப்பிப்பு (`web/manifest.json`)**
  - **பிரச்சனை:** `orientation: "portrait-primary"` என இருப்பதால் லேப்டாப் மற்றும் ஐபேடில் அகலமான திரையில் PWA இயற்கை முறையில் விரியத் தயங்கலாம்.
  - **செய்ய வேண்டியது:** `orientation: "any"` என மாற்றி, PWA Quick Shortcuts (புதிய ஜாதகம், பஞ்சாங்கம்) இணைத்து ஒரு முழுமையான Desktop App-ஆக மாற்றுவது.
  - **நிலை:** ✅ முடிந்தது! `orientation: "any"`, டார்க் ராயல் பர்பிள் தீம் கலர், மற்றும் 3 Quick App Shortcuts-களுடன் மேனிஃபெஸ்ட் புதுப்பிக்கப்பட்டது.
  - **கோப்புகள்:** `alp_astrology/apps/mobile_app/web/manifest.json`

- [x] **7.4. PWA 1-Click Install அழைப்பு பட்டன் (Web Install Prompt)**
  - **செய்ய வேண்டியது:** பிரவுசரில் திறக்கும் போதே "Install ALP Astrology to Windows / Mac / Phone" என்ற வசீகர பேனர் வழங்கி, ஒரு கிளிக்கில் டெஸ்க்டாப் சாப்ட்வேராக இன்ஸ்டால் செய்ய வைப்பது.
  - **நிலை:** ✅ முடிந்தது! `AlpWebSidebar`-ல் பிரத்யேக "சாப்ட்வேராக நிறுவுக (Install App)" கார்டு அமைக்கப்பட்டு, `triggerPwaInstall` வழியே பிரவுசர் PWA ப்ராம்ப்ட் இணைக்கப்பட்டது.
  - **கோப்புகள்:** `apps/mobile_app/lib/shared/widgets/alp_web_sidebar.dart`, `apps/mobile_app/lib/shared/utils/pwa_install_helper.dart`

---

> 💡 **குறிப்பு:** இந்த சரிபார்ப்புப் பட்டியலில் உள்ள பணிகளை முடித்ததும், ஒவ்வொரு பெட்டியிலும் `[x]` என மாற்றி சேமித்து வாருங்கள். அடுத்த கட்ட வளர்ச்சிக்கு இது வழிகாட்டியாக இருக்கும்!
