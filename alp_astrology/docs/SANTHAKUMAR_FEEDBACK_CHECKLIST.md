# வாடிக்கையாளர் சாந்தகுமார் பின்னூட்ட சரிபார்ப்புப் பட்டியல் (Santhakumar Client Feedback Checklist)

> **ஆவணம் உருவாக்கப்பட்ட தேதி:** 04-நவம்பர்-2026  
> **மூலம்:** வாடிக்கையாளர் சாந்தகுமார் WhatsApp வழியாக அனுப்பிய ஸ்கிரீன்ஷாட் பின்னூட்டங்கள் (`media_1793796227962_9e03e774.jpg` & `media_1793791853237_54e64a16.jpg`).

---

## 1. இலவச vs கட்டண பதிப்பு கட்டுப்பாடுகள் & UI மாற்றங்கள் (Free vs Paid Version & UI)

- [x] **1.1. லக்ன ஆரம்ப மற்றும் முடிவு நேரம் மறைத்தல் (Lagna Start & End Time)**
  * **கோரிக்கை:** `in tab horizontal view lagna starting and ending to be hidden permanently in free version`
  * **விளக்கம்:** டேப்லெட் / கிடைமட்ட பார்வையில் (Horizontal View) இலவச பதிப்பில் லக்னம் தொடங்கும் மற்றும் முடியும் நேரம் நிரந்தரமாக மறைக்கப்பட வேண்டும்; கட்டண பதிப்பில் மட்டுமே தெரிய வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`horoscope_charts_summary_strip.dart`-ல் `showDurationRanges` வாயிலாக இலவச பதிப்பில் மறைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `horoscope_charts_summary_strip.dart`, `horoscope_result_page.dart`

- [x] **1.2. தசா புக்தி சுருக்கி விரிக்கும் வசதி (Dasa Bukthi Collapsible/Hidden)**
  * **கோரிக்கை:** `dasa bukthi should also to be hidden, to be viewed as and when wanted`
  * **விளக்கம்:** தசா புக்தி திரை எப்போதும் திறந்திருக்காமல் மறைக்கப்பட்டு, பயனர் விரும்பும்போது மட்டும் க்ளிக் செய்து பார்க்கும் வசதி (Accordion / Toggle) அமைக்கப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`dasha_hierarchy_tab.dart`-ல் ஆரம்பத்தில் சுருக்கப்பட்டு, 'நடப்பு தசை விரி' / 'அனைத்தும் சுருக்கு' பட்டன் இணைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `dasha_hierarchy_tab.dart`

- [x] **1.3. ராசி கட்ட இடது/வலது ஓர இடைவெளி குறைப்பு (Eliminate Left/Right Cordon)**
  * **கோரிக்கை:** `cordon to left and right to be eliminated for more space and visibility only rasi button needed`
  * **விளக்கம்:** ராசி கட்டத்தின் இருபுறமும் உள்ள தேவையற்ற விளிம்பு இடைவெளிகளை (Padding/Borders) நீக்கி, சக்கரத்திற்கு அதிக இடம் கொடுத்து 'ராசி' பட்டன் மட்டும் தெளிவாகத் தெரிய வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`horoscope_result_page.dart`-ல் கிடைமட்ட வியூ padding சுருக்கப்பட்டு, 'குண்டலி' பட்டன் 'ராசி' என மாற்றப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `horoscope_result_page.dart`

- [x] **1.4. கிரக எழுத்துக்களின் அளவு பெரிதாக்குதல் (Planet Font Size)**
  * **கோரிக்கை:** `letters of planets font size to be improved`
  * **விளக்கம்:** ராசி மற்றும் நவாம்ச கட்டங்களில் உள்ள கிரகங்களின் பெயர்கள் / எழுத்துக்களின் அளவை (Font Size) பெரிதாக்கி வாசிப்பை எளிதாக்க வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`chart_planet_widget.dart`-ல் தமிழ் 14.0/15.5 -> 16.5/18.0 ஆகவும் ஆங்கிலம் 14.5/16.0 -> 17.0/18.5 ஆகவும் பெரிதாக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `chart_planet_widget.dart`

- [x] **1.5. இலவச பதிப்பில் கோட்சாரம் நீக்குதல் (Transit Data in Free Version)**
  * **கோரிக்கை:** `transit data in free version to be eliminated`
  * **விளக்கம்:** கோட்சார விவரங்கள் (Transit Data) இலவச பதிப்பில் அணுக முடியாதவாறு லாக் செய்யப்பட்டு, Paid பதிப்பில் மட்டுமே வழங்கப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`home_page.dart` மற்றும் `transit_data_page.dart`-ல் `PaidFeatureGatePage` வழியாக இலவச பதிப்பில் லாக் செய்யப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `transit_data_page.dart`, `home_page.dart`

- [x] **1.6. மாந்தி கிரகம் சேர்த்தல் (Maandhi in Rasi & Navamsa)**
  * **கோரிக்கை:** `maandhi to be added in rasi and navamsa chart`
  * **விளக்கம்:** மாந்தி / குளிகன் கணக்கீடு செய்யப்பட்டு ராசி மற்றும் நவாம்ச கட்டங்களில் சேர்க்கப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`alp_mandi_engine.dart` மூலம் மாந்தி சேர்க்கப்பட்டு இயங்குகிறது).

- [x] **1.7. இலவச பதிப்பில் நவாம்சம் மறைத்தல் (D9 Hidden in Free Version)**
  * **கோரிக்கை:** `d9 to hidden in free version`
  * **விளக்கம்:** நவாம்ச சக்கரம் (D9 Chart) இலவச பதிப்பில் மறைக்கப்பட்டு, கட்டண பதிப்பில் மட்டும் தெரிய வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`horoscope_result_screen.dart`-ல் `showRasiPlanetDegrees` [isPaid] மூலம் இலவச பதிப்பில் மறைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `horoscope_result_screen.dart`

- [x] **1.8. தசா புக்தி கிரக பெயர்களுக்கு பின் வரும் எண்கள் நீக்கம் (Numbers after Planet Names)**
  * **கோரிக்கை:** `number after planet names in dasa bukthi to be removed`
  * **விளக்கம்:** தசா புக்தி படிநிலையில் கிரக பெயருக்குப் பின் வரும் வரிசை எண்களை நீக்குதல் (`சுக்-2` போன்ற குழப்பங்கள் இன்றி தெளிவான பெயர்).
  * **நிலை:** ✅ முடிந்தது (`dasha_label_mapper.dart`-ல் `-1`, `-2` பின்னொட்டுகள் நீக்கப்பட்டு தூய பெயர் வழங்கப்பட்டது).

- [x] **1.9. கட்டண பதிப்பில் சிறப்பு குறியீடுகள் (Symbols * , - , () in Paid Version)**
  * **கோரிக்கை:** `* , - , () to be added in paid version`
  * **விளக்கம்:** கட்டண பதிப்பில் கிரகங்களின் நிலை அல்லது சிறப்பு கணிதங்களுக்கான குறிகள் (*, -, ()) காட்டப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`chart_planet.dart`, `chart_planet_widget.dart`, `chart_house_widget.dart` ஆகியவற்றில் உட்சத்திற்கு `*`, நீசத்திற்கு `-`, வக்கிரம் மற்றும் ராகு/கேது சாயா கிரகங்களுக்கு `()` குறியீடுகள் Paid பதிப்பில் (`isPaid` / `showPlanetDegrees`) மட்டும் தெரியுமாறும், இலவச பதிப்பில் எளிய தூய பெயர்களாக மட்டுமே தெரியுமாறும் அமைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `chart_planet.dart`, `chart_planet_widget.dart`, `chart_house_widget.dart`, `chart_data_mapper.dart`

- [x] **1.10. இலவச பதிப்பில் சூட்சும தசை & பிராண தசை மறைத்தல் / கட்டுப்படுத்துதல் (Sookshma / Prana Dasha Gating in Free Version)**
  * **கோரிக்கை:** `sugran dasha - need to show paid version only` (வாடிக்கையாளர் சாந்தகுமார் ஆடியோ குறிப்பு: 'sugran' என்பது சூட்சும தசை / Sookshma dasha-வின் ஒலிவடிவம்).
  * **விளக்கம்:** தசா புக்தி பட்டியலில் முதல் 3 நிலைகள் (மகாதசை, அந்தர்தசை, பிரத்யந்தர்தசை) இலவச பதிப்பில் தெரியலாம். 4வது நிலையான சூட்சும தசை (Sookshmadasha) மற்றும் 5வது நிலையான பிராண தசை (Pranadasha) ஆகியவற்றை Paid பதிப்பில் மட்டுமே விரிவுபடுத்தவும் பார்க்கவும் முடியும். இலவச பதிப்பில் பூட்டப்பட்ட குறியீடும் (Lock icon), தட்டினால் கட்டண பதிப்பிற்கு மேம்படுத்துவதற்கான வழிகாட்டலும் (Upgrade Action) வழங்கப்படும்.
  * **நிலை:** ✅ முடிந்தது (`dasha_hierarchy_tab.dart`, `dasha_row.dart`, `dasha_hero_card.dart`, `dasha_current_path_view.dart`, `alp_dasha_current_path_view.dart`, `chart_meta_footer_mapper.dart`, `horoscope_chart_meta_strips.dart`, `horoscope_result_page.dart` ஆகியவற்றில் இலவச பதிப்பில் சூட்சும & பிராண தசைகள் முழுமையாகக் கட்டுப்படுத்தப்பட்டு Paid பதிப்பில் மட்டும் திறக்கப்படுமாறு வெற்றிகரமாக அமைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `dasha_hierarchy_tab.dart`, `dasha_row.dart`, `dasha_hero_card.dart`, `dasha_current_path_view.dart`, `alp_dasha_current_path_view.dart`, `chart_meta_footer_mapper.dart`, `horoscope_chart_meta_strips.dart`, `horoscope_result_page.dart`

- [x] **1.11. இலவச பதிப்பில் திதி சூன்யம் மறைத்தல் (Thithi Soonyam Hidden in Free Version)**
  * **கோரிக்கை:** `thithi soonyam hide in free but to be available in paid version`
  * **விளக்கம்:** திதி சூன்ய ராசிகள் மற்றும் சூன்ய கிரகங்கள் இலவச பதிப்பில் தெரியக்கூடாது; கட்டண பதிப்பில் மட்டுமே காட்டப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`chart_data_mapper.dart`-ல் `showSoonya` வாயிலாக இலவச பதிப்பில் மறைக்கப்பட்டு, கட்டண பதிப்பில் மட்டும் தெரியுமாறு அமைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `chart_data_mapper.dart`, `horoscope_result_screen.dart`

- [x] **1.12. இலவச பதிப்பில் ALP தசா விரிவு மறைத்தல் (ALP Dasa Out Expansion)**
  * **கோரிக்கை:** `alp dasa out expantion should not be available in free version`
  * **விளக்கம்:** ALP தசாவின் ஆழமான படிநிலை விரிவு (4-வது, 5-வது துணை நிலைகள்) இலவச பதிப்பில் லாக் செய்யப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`alp_dasha_hierarchy_tab.dart` மற்றும் `alp_dasha_display_mapper.dart`-ல் ஆழமான நிலைகள் இலவச பதிப்பில் லாக் செய்யப்பட்டன).
  * **தொடர்புடைய கோப்புகள்:** `alp_dasha_hierarchy_tab.dart`, `alp_dasha_display_mapper.dart`

- [x] **1.13. பிறந்த தேதி தட்டச்சு மென்மையாக்குதல் (DOB Typing Smoothness in Tab)**
  * **கோரிக்கை:** `in tab while typing date of birth it is not smooth in typing numbers`
  * **விளக்கம்:** டேப்லெட்டில் பிறந்த தேதி உள்ளிட்ட எண்களை தட்டச்சு செய்யும்போது கீபோர்டு மற்றும் ஃபீல்டு இன்புட் மென்மையாக (smooth) அமைய வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`alp_birth_date_input.dart`-ல் numeric-only options, auto-suggestions off, மற்றும் PostFrame focus transition இணைக்கப்பட்டு விசைப்பலகை உள்ளீடு மென்மையாக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `alp_birth_date_input.dart`

---

## 2. பஞ்சாங்கம் & நேரக் கணிதத் திருத்தங்கள் (Panchangam & Timing Calculations)

- [x] **2.1. ஜாதகத்தில் உள்ள பஞ்சாங்க விவரங்கள் முரண்பாடு (Panchangam Details Inside Horoscope)**
  * **கோரிக்கை:** `panjangan details inside horoscope mismatch`
  * **விளக்கம்:** ஜாதக முடிவுகள் பக்கத்தில் உள்ள பஞ்சாங்க அட்டையும், பிரதான பஞ்சாங்க பக்கமும் 100% ஒரே மாதிரியான மதிப்புகளைக் காட்ட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`horoscope_panchangam_tab.dart`-ல் பிறந்த நேரம் `moment: referenceMoment` வழியாக அனுப்பப்பட்டு, ஜாதகக் கட்டத்தின் அதே கிரக/நட்சத்திர நிலைகளுடன் 100% துல்லியமாக ஒருங்கிணைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `horoscope_panchangam_tab.dart`, `panchangam_day_provider.dart`

- [x] **2.2. லக்ன ஆரம்ப மற்றும் முடிவு நேர 12 மணி நேர வேறுபாடு (Lagna Start/End Timing Mismatch - 12h Error)**
  * **கோரிக்கை:** `lagna starting and end timing mismatch` & `error around 12 hours`
  * **விளக்கம்:** லக்ன ஆரம்ப/முடிவு நேரத்தில் ஏற்பட்ட AM/PM மற்றும் 12 மணி நேரக் கணக்கீட்டு வேறுபாடு சரிசெய்யப்படுதல்.
  * **நிலை:** ✅ முடிந்தது.

- [x] **2.3. கிழமை சூரிய உதயத்திற்கு பிறகே மாறுதல் (Weekday Starts After Sunrise)**
  * **கோரிக்கை:** `week data t to mention as day mention is after sunrise`
  * **விளக்கம்:** ஜோதிட மரபுப்படி நள்ளிரவு 12 மணிக்கு கிழமை மாறாமல், உள்ளூர் சூரிய உதயத்திற்குப் பிறகே அடுத்த கிழமையாக மாற வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`panchangam_calculator.dart`-ல் `effectiveVedicDay = date.isBefore(riseSet.sunrise) ? day.subtract(1 day) : day` முறைப்படி சூரிய உதயத்தின் பின்னரே கிழமை மற்றும் ராகு/எமகண்டப் பகுதிகள் மாறும் வகையில் அமைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `panchangam_calculator.dart`, `panchangam_day_provider.dart`

- [x] **2.4. நட்சத்திர முடிவு நேரம் குறிப்பிடுதல் (Natchatram End Time to be Mentioned)**
  * **கோரிக்கை:** `natchatram end time to be mentioned`
  * **விளக்கம்:** ஜாதகத்திலும் பஞ்சாங்கத்திலும் நடப்பு நட்சத்திரம் முடியும் நேரம் (End Time) தெளிவாகக் காட்டப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`panchangam_hero_card.dart` மற்றும் `horoscope_panchangam_list.dart`-ல் நட்சத்திரம் முடியும் நேரம் `முடிவு DD-MMM-YYYY HH:mm:ss` என இணைக்கப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `panchangam_hero_card.dart`, `horoscope_panchangam_list.dart`

- [x] **2.5. பஞ்ச பட்சி செயல் முடிவு நேரம் குறிப்பிடுதல் (Pancha Pakshi Seyal End Time)**
  * **கோரிக்கை:** `pancha pakshi seyal ending time to be mentioned`
  * **விளக்கம்:** பஞ்ச பட்சியின் நடப்பு செயல் (அரசு, உண், நடை போன்றவை) முடியும் நேரம் பஞ்சாங்க கார்டில் குறிப்பிடப்பட வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`panchangam_calculator.dart`-ல் நடப்பு யாமத்தின் `startAt`, `endAt` அமைக்கப்பட்டு `panchangam_hero_card.dart` மற்றும் `panchangam_grid_tab.dart`-ல் செயல் முடியும் நேரம் காட்சிப்படுத்தப்பட்டது).
  * **தொடர்புடைய கோப்புகள்:** `panchangam_hero_card.dart`, `panchangam_grid_tab.dart`, `horoscope_panchangam_list.dart`

- [x] **2.6. கரணங்களின் தமிழ் எழுத்துப் பிழைகள் (Tamil Spelling in Karanams)**
  * **கோரிக்கை:** `tamil spelling mistakes in names of your karanam`
  * **விளக்கம்:** 11 கரணங்களுக்கும் வாடிக்கையாளர் தந்த சரியான தமிழ் எழுத்துக்கள் (1. பவம், 2. பாலவம், 3. கௌலவம், 4. தைதுலை, 5. கரசை, 6. வணிசை, 7. பத்திரை, 8. சகுனி, 9. சதுஷ்பாதம், 10. நாகவம், 11. கிம்ஸ்துக்னம்).
  * **நிலை:** ✅ முடிந்தது (`panchangam_display_mapper.dart`).

- [x] **2.7. நட்சத்திர நாம எழுத்துக்கள் பொருத்தம் (Nama Ezhuthukkal Mismatch)**
  * **கோரிக்கை:** `nama ezhuthukkal is mismatch`
  * **விளக்கம்:** நட்சத்திர பாதங்களுக்கான நாம எழுத்துக்களை (Syllables) பாரம்பரிய தமிழ் மரபுப்படி சரிசெய்தல்.
  * **நிலை:** ✅ முடிந்தது (`panchangam_calculator.dart` மற்றும் `panchangam_display_mapper.dart`-ல் 27 நட்சத்திரங்களின் அனைத்து பாதங்களுக்கும் சரியான தமிழ் மற்றும் ஆங்கில நாம எழுத்துக்கள் முழுமையாக இணைக்கப்பட்டன).
  * **தொடர்புடைய கோப்புகள்:** `panchangam_calculator.dart`, `panchangam_display_mapper.dart`

- [x] **2.8. ஜாதகத்தில் நட்சத்திரம் பிறந்த நேரப்படி அமைதல் (Nakshatra by Birth Time Not Sunrise)**
  * **கோரிக்கை:** `nakshatra to be marked according to the birth time not on sunrise inside horoscope`
  * **விளக்கம்:** ஜாதகத்திற்குள் நட்சத்திரம் சூரிய உதய நேரப்படி அமையாமல் குழந்தையின் துல்லியமான பிறந்த நேர சந்திர நிலையை வைத்து கணக்கிடப்படுதல்.
  * **நிலை:** ✅ முடிந்தது (`horoscope_panchangam_tab.dart` மற்றும் `panchangam_day_provider.dart`-ல் `moment: referenceMoment` துல்லியமாக இணைக்கப்பட்டது).

- [x] **2.9. எமகண்ட நேரம் திருத்தம் (Emakandam Time Mismatch)**
  * **கோரிக்கை:** `emakandam time mismatch`
  * **விளக்கம்:** வாரத்தின் எமகண்ட பகுதிக் கணக்கீடு சரிசெய்தல்.
  * **நிலை:** ✅ முடிந்தது.

- [x] **2.10. சூரிய உதய நேர நொடிகள் திருத்தம் (Sunrise Timing Seconds Mismatch)**
  * **கோரிக்கை:** `sunrise timing mismatch in second du`
  * **விளக்கம்:** சூரிய உதயம் Tip of Disc முறைப்படி நொடிகள் துல்லியத்தில் பிற பஞ்சாங்கங்களுடன் ஒத்துப்போகுமாறு அமைத்தல்.
  * **நிலை:** ✅ முடிந்தது.

- [x] **2.11. ALP க்ளிக் செய்தால் ARP செல்வதைத் தடுத்தல் (ALP Navigation in Free Version)**
  * **கோரிக்கை:** `when clicked in alp it goes to arp dasa bukthi in free version`
  * **விளக்கம்:** ALP டேப் க்ளிக் செய்யும்போது நேராக ALP-க்கு மட்டுமே செல்ல வேண்டும்.
  * **நிலை:** ✅ முடிந்தது.

---

## 3. கட்டண பதிப்பு ஆய்வுகள் & விருப்பத்தேர்வுகள் (Paid Version & Settings)

- [ ] **3.1. கிரகங்களின் பாகை துல்லியம் (Degrees of Planets Mismatch)**
  * **கோரிக்கை:** `degrees of planets mismatch`
  * **விளக்கம்:** கோளங்களின் பாகை, கலை, விகலைகள் பழைய ALP சாப்ட்வேர் லாகிரி மதிப்புகளோடு 100% ஒத்துப்போவதை உறுதி செய்தல்.
  * **தொடர்புடைய கோப்புகள்:** `swiss_ephemeris_service.dart`, `ayanamsa_preference_service.dart`

- [x] **3.2. செட்டிங்ஸில் True Node / Mean Node மாற்றம் உடனே செயல்படுதல் (Lunar Node Reactivity)**
  * **கோரிக்கை:** `in settings lunar node calculation true and mean no changes happen after changing`
  * **விளக்கம்:** செட்டிங்ஸில் True Node அல்லது Mean Node மாற்றினால் உடனடியாக ஜாதகம் மற்றும் கோட்சாரத்தில் கிரக நிலைகள் மாற வேண்டும்.
  * **நிலை:** ✅ முடிந்தது (`planet_rasi_transit_provider.dart` & `engine_provider.dart` இணைக்கப்பட்டது).

---

## 4. முந்தைய மெசேஜில் முடித்தவை (Previous WhatsApp Message Completed Items)

- [x] **4.1. பஞ்ச பட்சி மெயின் பேஜ் முரண்பாடு (Pancha Pakshi Main Page Mismatch)**
  * `panjapakshi detools inside panjaangam gendral in main page mismatch`
  * சாவு என்று வராமல் நடப்பு யாமத்தில் அரசு செய்யும் பட்சி இணைக்கப்பட்டது.

- [x] **4.2. பஞ்சபூத தத்துவம் திருத்தம் (Pancha Bhoota Concept Wrong)**
  * `panja boodham concept wrong`
  * 7 கிழமைகளுக்கும் கிரக தத்துவப்படி ஆரம்ப பூதங்களும், 30, 24, 18, 12, 6 நிமிட கால அளவுகளும் அமைக்கப்பட்டன.

- [x] **4.3. முக்குண வேளை திருத்தம் (Mukkuna Velai Total Mismatch)**
  * `mukkuna velai total mismatch`
  * திங்கள் சாத்வீகம் (0) மற்றும் செவ்வாய் ராக்ஷஸம் (1) தலைகீழ் பிழை சரிசெய்யப்பட்டது.

- [x] **4.4. கோட்சார நிமிட வேறுபாடு திருத்தம் (Transit Data Minutes Variation)**
  * `transit data minites variation`
  * பைனரி தேடல் 2 வினாடிகள் துல்லியத்திற்கு மாற்றப்பட்டு, அயனாம்ச தேர்வுடன் இணைக்கப்பட்டது.

- [x] **4.5. வாடிக்கையாளர் பேக்கப் வசதி (Vaadikkaiyalar Backup Not Available)**
  * `vaadikkaiyalar backup not available`
  * Share/Save Backup File (WhatsApp, Files), JSON Restore, மற்றும் Google Drive Sync வசதி சேர்க்கப்பட்டது.

- [x] **4.6. புதிய ஊர்களை சேர்க்கும் வசதி (City Names to be Added)**
  * `city names to be added.`
  * ஆப்பில் இல்லாத ஊர்களை பயனரே சேர்க்கும் `ADD NEW LOCATION` வசதி Lat/Long & GPS உடன் உருவாக்கப்பட்டது.

---

## 5. எதிர்கால புதிய மாட்யூல்கள் (Future Modules - Deferred by User)

- [ ] **5.1. எண் கணிதம் (Numerology Application in Main Page)**
  * `numerology application in main page?`
- [ ] **5.2. திருமணப் பொருத்தம் (Thirumana Porutham - Traditional 10/12 Porutham)**
- [ ] **5.3. ALP திருமணப் பொருத்தம் (ALP Thirumana Porutham)**
- [ ] **5.4. பங்குச் சந்தை (Share Market Astrology)**
- [ ] **5.5. பேஸிக் மற்றும் அட்வான்ஸ் தனித்தனி பிரீமியம் செட்டப் (Separate Premium Setup for Basic & Advance)**
