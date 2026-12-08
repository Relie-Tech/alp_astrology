const http = require('http');
const fs = require('fs');
const path = require('path');
const Astronomy = require('astronomy-engine');

const PORT = process.env.PORT || 8085;
const INDEX_FILE = path.join(__dirname, 'index.html');
const RULES_FILE = path.join(__dirname, '..', 'alp_astra_rules', 'alp_rules.json');
const ENV_FILE = path.join(__dirname, '.env');

if (fs.existsSync(ENV_FILE)) {
  for (const line of fs.readFileSync(ENV_FILE, 'utf8').split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.+)\s*$/i);
    if (m && !process.env[m[1]]) process.env[m[1]] = m[2].trim();
  }
}

let ruleBank = { rules: {} };
try {
  const raw = fs.readFileSync(RULES_FILE, 'utf8');
  ruleBank = JSON.parse(raw);
  console.log(`Loaded ALP Rule Bank: ${ruleBank.totalSets || Object.keys(ruleBank.rules).length} sets, ${ruleBank.totalPoints || 0} points.`);
} catch (err) {
  console.error('Failed to load alp_rules.json:', err.message);
}

const RASI_NAMES = ['மேஷம்', 'ரிஷபம்', 'மிதுனம்', 'கடகம்', 'சிம்மம்', 'கன்னி', 'துலாம்', 'விருச்சிகம்', 'தனுசு', 'மகரம்', 'கும்பம்', 'மீனம்'];
const TAMIL_MONTHS = ['ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்', 'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்'];
const RASI_LORDS = [
  'செவ்வாய்', 'சுக்கிரன்', 'புதன்', 'சந்திரன்', 'சூரியன்', 'புதன்',
  'சுக்கிரன்', 'செவ்வாய்', 'குரு', 'சனி', 'சனி', 'குரு'
];

const PLANETS = [
  { body: 'Sun', code: 'Su', tamil: 'சூரியன்' },
  { body: 'Moon', code: 'Mo', tamil: 'சந்திரன்' },
  { body: 'Mars', code: 'Ma', tamil: 'செவ்வாய்' },
  { body: 'Mercury', code: 'Me', tamil: 'புதன்' },
  { body: 'Jupiter', code: 'Ju', tamil: 'குரு' },
  { body: 'Venus', code: 'Ve', tamil: 'சுக்கிரன்' },
  { body: 'Saturn', code: 'Sa', tamil: 'சனி' },
];

const LORD_TO_CODE = {
  'சூரியன்': 'Su', 'சந்திரன்': 'Mo', 'செவ்வாய்': 'Ma',
  'புதன்': 'Me', 'குரு': 'Ju', 'சுக்கிரன்': 'Ve', 'சனி': 'Sa',
  'ராகு': 'Ra', 'கேது': 'Ke',
};

const REMEDY_BY_LORD = {
  'சூரியன்': 'ஞாயிறு தோறும் சிவபெருமானுக்கு நெய் தீபம் ஏற்றி, காலையில் சூரிய நமஸ்காரம் செய்யுங்கள்.',
  'சந்திரன்': 'திங்கள் தோறும் அம்பாளுக்குப் பால்/நெய் தீபம் ஏற்றி, இரவில் 10 நிமிடம் தியானம் செய்யுங்கள்.',
  'செவ்வாய்': 'செவ்வாய் தோறும் முருகப்பெருமானை வழிபட்டு, கோபத்தைக் குறைத்து நிதானமாக முடிவெடுங்கள்.',
  'புதன்': 'புதன் தோறும் பெருமாளுக்குத் துளசி சாற்றி வழிபட்டு, முக்கிய ஒப்பந்தங்களை எழுத்துப்பூர்வமாகச் செய்யுங்கள்.',
  'குரு': 'வியாழன் தோறும் தட்சிணாமூர்த்திக்கு மஞ்சள் மலர் சாற்றி, பெரியோர்/குரு ஆசி பெறுங்கள்.',
  'சுக்கிரன்': 'வெள்ளி தோறும் மகாலட்சுமிக்கு நெய் தீபம் ஏற்றி, குடும்ப ஒற்றுமைக்கு முக்கியத்துவம் கொடுங்கள்.',
  'சனி': 'சனி தோறும் அனுமன்/சனீஸ்வரருக்கு நல்லெண்ணெய் தீபம் ஏற்றி, ஏழைகளுக்கு அன்னதானம் செய்யுங்கள்.',
};

const TOPIC_MAP = [
  {
    id: 'mother',
    label: 'தாயார் & குடும்ப உறவு (Mother)',
    keywords: ['amma', 'mother', 'mom', 'அம்மா', 'தாய்', 'தாயார்', 'அன்னையார்'],
    houses: [4, 2, 1],
    karaka: 'Mo',
    ruleFilter: ['தாய்', 'தாயார்', 'தாயின்', 'தாய்வழி'],
    ctaType: 'consult',
  },
  {
    id: 'father',
    label: 'தந்தையார் உறவு (Father)',
    keywords: ['appa', 'father', 'dad', 'அப்பா', 'தந்தை', 'தந்தையார்'],
    houses: [9, 10, 1],
    karaka: 'Su',
    ruleFilter: ['தந்தை', 'தந்தையின்', 'தந்தையுடன்'],
    ctaType: 'consult',
  },
  {
    id: 'siblings',
    label: 'சகோதர உறவு (Siblings)',
    keywords: ['brother', 'sister', 'thambi', 'anna', 'akka', 'thangai', 'சகோதர', 'தம்பி', 'அண்ணன்', 'தங்கை', 'அக்கா'],
    houses: [3, 11],
    karaka: 'Ma',
    ruleFilter: ['சகோதர'],
    ctaType: 'consult',
  },
  {
    id: 'career',
    label: 'தொழில் & வேலை (Career)',
    keywords: ['தொழில்', 'வேலை', 'வியாபாரம்', 'career', 'job', 'business', 'work', 'velai', 'vela', 'thozhil', 'promotion', 'பதவி', 'office'],
    houses: [10, 11, 1, 6, 7],
    ruleFilter: ['தொழில்', 'அரசு', 'நிர்வாக', 'வியாபார', 'பதவி', 'வேலை', 'முன்னேற்ற', 'லாபம்', 'ஆலோசனை', 'தொடங்க'],
    ctaType: 'class',
  },
  {
    id: 'finance',
    label: 'பணம் & நிதி (Finance)',
    keywords: ['பணம்', 'நிதி', 'வருமானம்', 'சம்பளம்', 'கடன்', 'பங்கு', 'money', 'finance', 'income', 'debt', 'panam', 'salary', 'லாபம்', 'kadan'],
    houses: [2, 11, 6, 8, 9],
    ruleFilter: ['பணம்', 'வருமான', 'செல்வ', 'சேமி', 'லாப', 'முதலீ', 'நிதி', 'கடன்', 'வங்கி'],
    ctaType: 'consult',
  },
  {
    id: 'marriage',
    label: 'திருமணம் & குடும்பம் (Marriage & Family)',
    keywords: ['திருமணம்', 'கல்யாணம்', 'காதல்', 'மனைவி', 'கணவன்', 'குடும்பம்', 'marriage', 'love', 'family', 'kalyanam', 'partner', 'tunai', 'wife', 'husband', 'manaivi', 'kanavan'],
    houses: [7, 2, 5, 1],
    ruleFilter: ['திருமண', 'துணை', 'குடும்ப', 'காதல்', 'உறவு', 'தம்பதி', 'பேச்சு'],
    ctaType: 'consult',
  },
  {
    id: 'property',
    label: 'வீடு, நிலம் & வாகனம் (Property)',
    keywords: ['வீடு', 'நிலம்', 'சொத்து', 'வாகனம்', 'கார்', 'house', 'land', 'property', 'vehicle', 'veedu', 'nilam', 'sothu', 'car'],
    houses: [4, 2, 11],
    ruleFilter: ['வீடு', 'நிலம்', 'சொத்து', 'வாகன', 'ரியல் எஸ்டேட்', 'கட்டுமான'],
    ctaType: 'consult',
  },
  {
    id: 'education',
    label: 'கல்வி & குழந்தைகள் (Education & Children)',
    keywords: ['கல்வி', 'படிப்பு', 'குழந்தை', 'புத்திர', 'தேர்வு', 'education', 'study', 'child', 'children', 'padippu', 'exam', 'kulandhai', 'kuzhandhai', 'son', 'daughter', 'magan', 'magal'],
    houses: [5, 9, 1, 4],
    ruleFilter: ['கல்வி', 'குழந்தை', 'அறிவு', 'ஆசிரியர்', 'மாணவ', 'ஆராய்ச்சி', 'ஜோதிட'],
    ctaType: 'class',
  },
  {
    id: 'foreign',
    label: 'வெளிநாடு & ஆன்மிகம் (Foreign & Spiritual)',
    keywords: ['வெளிநாடு', 'பயணம்', 'ஆன்மிகம்', 'கோயில்', 'foreign', 'abroad', 'visa', 'travel', 'spiritual', 'velinadu'],
    houses: [12, 9, 3],
    ruleFilter: ['வெளிநா', 'பயண', 'ஆன்மிக', 'ஆன்மீக', 'தியான', 'புனித', 'கோயில்'],
    ctaType: 'consult',
  },
  {
    id: 'health',
    label: 'உடல்நலம் & மன அமைதி (Health)',
    keywords: ['உடல்', 'ஆரோக்கியம்', 'நோய்', 'மருத்துவ', 'மன', 'health', 'medical', 'udambu', 'stress', 'noi', 'aarokiyam'],
    houses: [6, 8, 1, 12],
    ruleFilter: ['மருத்துவ', 'உடல்', 'நோய்', 'கவனம்', 'மன', 'வயிறு', 'ஆரோக்கிய', 'உழைப்பு', 'தொந்தரவு'],
    ctaType: 'consult',
  },
];

const EXALTED_RASI = { Su: 0, Mo: 1, Ma: 9, Me: 5, Ju: 3, Ve: 11, Sa: 6 };
const DEBILITATED_RASI = { Su: 6, Mo: 7, Ma: 3, Me: 11, Ju: 9, Ve: 5, Sa: 0 };
const OWN_RASI = { Su: [4], Mo: [3], Ma: [0, 7], Me: [2, 5], Ju: [8, 11], Ve: [1, 6], Sa: [9, 10] };
const COMBUST_ORB = { Mo: 12, Ma: 17, Me: 14, Ju: 11, Ve: 10, Sa: 15 };

function computeGrahaPlacements(birthIso, alpRasiIdx, janmaLagnaIdx) {
  if (!birthIso) return [];
  const d = new Date(birthIso);
  if (isNaN(d.getTime())) return [];
  const year = d.getUTCFullYear();
  const ayanamsa = 23.85 + (year - 2000) * (50.29 / 3600.0);

  let sunLon = 0;
  const list = PLANETS.map((p) => {
    const vec = Astronomy.GeoVector(p.body, d, true);
    const ecl = Astronomy.Ecliptic(vec);
    const siderealLon = ((ecl.elon - ayanamsa) % 360 + 360) % 360;
    if (p.code === 'Su') sunLon = siderealLon;
    const rasiIdx = Math.floor(siderealLon / 30.0) % 12;
    const houseFromAlp = ((rasiIdx - alpRasiIdx + 12) % 12) + 1;
    const houseFromJanma = ((rasiIdx - janmaLagnaIdx + 12) % 12) + 1;

    let dignity = 'neutral';
    if (EXALTED_RASI[p.code] === rasiIdx) dignity = 'exalted';
    else if (DEBILITATED_RASI[p.code] === rasiIdx) dignity = 'debilitated';
    else if (OWN_RASI[p.code]?.includes(rasiIdx)) dignity = 'own';

    return {
      ...p,
      siderealLon,
      rasiIdx,
      rasiName: RASI_NAMES[rasiIdx],
      degInSign: (siderealLon % 30).toFixed(1),
      houseFromAlp,
      houseFromJanma,
      dignity,
      isCombust: false,
      inDusthana: [6, 8, 12].includes(houseFromAlp),
    };
  });

  // Check combustion (அஸ்தங்கம்) against Sun
  for (const g of list) {
    if (g.code !== 'Su' && COMBUST_ORB[g.code]) {
      let diff = Math.abs(g.siderealLon - sunLon);
      if (diff > 180) diff = 360 - diff;
      if (diff <= COMBUST_ORB[g.code]) g.isCombust = true;
    }
  }

  // Compute Rahu & Ketu (Mean Lunar Node)
  const jd = d.getTime() / 86400000.0 + 2440587.5;
  const T = (jd - 2451545.0) / 36525.0;
  const meanNodeTropical = 125.04452 - 1934.136261 * T + 0.0020708 * T * T + (T * T * T) / 450000.0;
  const rahuSidereal = ((meanNodeTropical - ayanamsa) % 360 + 360) % 360;
  const ketuSidereal = (rahuSidereal + 180.0) % 360.0;

  for (const node of [
    { body: 'Rahu', code: 'Ra', tamil: 'ராகு', lon: rahuSidereal },
    { body: 'Ketu', code: 'Ke', tamil: 'கேது', lon: ketuSidereal },
  ]) {
    const rasiIdx = Math.floor(node.lon / 30.0) % 12;
    const houseFromAlp = ((rasiIdx - alpRasiIdx + 12) % 12) + 1;
    list.push({
      body: node.body,
      code: node.code,
      tamil: node.tamil,
      siderealLon: node.lon,
      rasiIdx,
      rasiName: RASI_NAMES[rasiIdx],
      degInSign: (node.lon % 30).toFixed(1),
      houseFromAlp,
      houseFromJanma: ((rasiIdx - janmaLagnaIdx + 12) % 12) + 1,
      dignity: 'neutral',
      isCombust: false,
      inDusthana: [6, 8, 12].includes(houseFromAlp),
    });
  }

  return list;
}

function detectTopic(question) {
  const q = (question || '').toLowerCase();
  for (const topic of TOPIC_MAP) {
    if (topic.keywords.some((kw) => q.includes(kw))) return topic;
  }
  return {
    id: 'general',
    label: 'முழு ALP ஜாதக வழிகாட்டுதல்',
    houses: [1, 10, 11, 7, 9],
    ruleFilter: [],
    ctaType: 'class',
  };
}

function pickPoints(ruleKey, filterWords, limit = 4, strictOnly = false) {
  const entry = ruleBank.rules?.[ruleKey];
  if (!entry || !Array.isArray(entry.points)) return [];
  if (!filterWords || filterWords.length === 0) return entry.points.slice(0, limit);
  const matched = entry.points.filter((pt) => filterWords.some((w) => pt.includes(w)));
  if (strictOnly || matched.length >= limit) return matched.slice(0, limit);
  const rest = entry.points.filter((pt) => !matched.includes(pt));
  return [...matched, ...rest].slice(0, limit);
}

function buildDeepRuleContext(profile, topic, grahas) {
  const alpIdx = Number(profile.alpRasiIdx ?? 0);
  const alpLordName = profile.alpLord || RASI_LORDS[alpIdx] || 'குரு';
  const primaryCode = LORD_TO_CODE[alpLordName] || 'Ju';

  const sections = [];
  const chartProofs = [];
  const afflictions = [];
  const strictFilter = topic.id !== 'general';

  function describePlanet(g) {
    const tags = [];
    if (g.isCombust) tags.push('சூரியனுடன் நெருக்கமான நிலை');
    return tags.length > 0 ? ` [${tags.join(', ')}]` : '';
  }

  // 1. Real planets sitting in the topic's houses relative to ALP Lagna
  if (grahas.length > 0) {
    for (const house of topic.houses) {
      const inHouse = grahas.filter((g) => g.houseFromAlp === house);
      for (const g of inHouse) {
        chartProofs.push(`${house}-ஆம் பாவத்தில் ${g.tamil} (${g.rasiName}${describePlanet(g)})`);
        if (g.dignity === 'debilitated' || g.isCombust) {
          const reasons = [];
          if (g.dignity === 'debilitated') reasons.push('உணர்வுரீதியான அழுத்தம் தரும் நிலையில்');
          if (g.isCombust) reasons.push('சூரியனுடன் மிக நெருக்கமான நிலையில்');
          afflictions.push(`ALP ${house}-ஆம் பாவத்தில் உள்ள ${g.tamil} (${g.rasiName}) ${reasons.join(' மற்றும் ')} உள்ளார்`);
        }
        const pts = pickPoints(`${g.code}${house}`, topic.ruleFilter, 3, strictFilter);
        if (pts.length > 0) {
          sections.push({
            source: `உங்கள் ஜாதகத்தில் ALP ${house}-ல் ${g.tamil} (${g.rasiName}${describePlanet(g)})`,
            points: pts,
          });
        }
      }
    }

    // Also include ALP Lagna Lord's ACTUAL house placement from ALP Lagna (strictly filtered for specific topics)
    const alpLordGraha = grahas.find((g) => g.code === primaryCode);
    if (alpLordGraha) {
      chartProofs.unshift(`ALP லக்னாதிபதி ${alpLordGraha.tamil} → ${alpLordGraha.houseFromAlp}-ஆம் பாவத்தில் (${alpLordGraha.rasiName}${describePlanet(alpLordGraha)})`);
      const lordActualPts = pickPoints(`${alpLordGraha.code}${alpLordGraha.houseFromAlp}`, topic.ruleFilter, 3, strictFilter);
      if (lordActualPts.length > 0) {
        sections.push({
          source: `ALP லக்னாதிபதி ${alpLordGraha.tamil} ${alpLordGraha.houseFromAlp}-ல் அமர்ந்த பலம்`,
          points: lordActualPts,
        });
      }
    }
  }

  // 2. Topic House Lord's actual placement + Karaka affliction check
  const primaryHouse = topic.houses[0] || 1;
  const targetRasiIdx = (alpIdx + primaryHouse - 1) % 12;
  const targetLordName = RASI_LORDS[targetRasiIdx];
  const targetLordCode = LORD_TO_CODE[targetLordName] || primaryCode;
  const targetLordGraha = grahas.find((g) => g.code === targetLordCode);

  if (targetLordGraha) {
    chartProofs.push(`${primaryHouse}-ஆம் பாவகாதிபதி ${targetLordGraha.tamil} → ${targetLordGraha.houseFromAlp}-ஆம் பாவத்தில்${describePlanet(targetLordGraha)}`);
    if (targetLordGraha.inDusthana || targetLordGraha.dignity === 'debilitated' || targetLordGraha.isCombust) {
      afflictions.push(`${primaryHouse}-ஆம் பாவகாதிபதி ${targetLordGraha.tamil} ALP ${targetLordGraha.houseFromAlp}-ஆம் பாவத்தில்${describePlanet(targetLordGraha)} உள்ளார் — இதனால் இந்த விஷயத்தில் மனஸ்தாபம், இடைவெளி அல்லது தடைகள் ஏற்பட வாய்ப்புள்ளது`);
    }
    const pts = pickPoints(`${targetLordGraha.code}${targetLordGraha.houseFromAlp}`, topic.ruleFilter, 3, strictFilter);
    if (pts.length > 0) {
      sections.push({
        source: `${primaryHouse}-ஆம் பாவகாதிபதி ${targetLordGraha.tamil} (${targetLordGraha.houseFromAlp}-ஆம் பாவம்${describePlanet(targetLordGraha)})`,
        points: pts,
      });
    }
  }

  if (topic.karaka) {
    const karakaGraha = grahas.find((g) => g.code === topic.karaka);
    if (karakaGraha && (karakaGraha.dignity === 'debilitated' || karakaGraha.isCombust || karakaGraha.inDusthana)) {
      afflictions.push(`இதற்கான காரகன் ${karakaGraha.tamil} (${karakaGraha.rasiName}, ALP ${karakaGraha.houseFromAlp}-ஆம் பாவத்தில்)${describePlanet(karakaGraha)} சற்று அழுத்தம் தரும் அமைப்பில் உள்ளார்`);
    }
  }

  // Ensure we always have topic-relevant points from the karaka / primary house
  if (sections.length === 0 && topic.karaka) {
    const karakaGraha = grahas.find((g) => g.code === topic.karaka);
    if (karakaGraha) {
      chartProofs.push(`காரகன் ${karakaGraha.tamil} → ${karakaGraha.houseFromAlp}-ல் (${karakaGraha.rasiName}${describePlanet(karakaGraha)})`);
      const kPts = pickPoints(`${karakaGraha.code}${karakaGraha.houseFromAlp}`, topic.ruleFilter, 4, true);
      if (kPts.length > 0) sections.push({ source: `காரகன் ${karakaGraha.tamil} (${karakaGraha.houseFromAlp}-ல்)`, points: kPts });
    }
    const kPrimaryPts = pickPoints(`${topic.karaka}${primaryHouse}`, topic.ruleFilter, 4, true);
    if (kPrimaryPts.length > 0) sections.push({ source: `${primaryHouse}-ஆம் பாவக காரகப் பலன்`, points: kPrimaryPts });
  }
  if (sections.length === 0) {
    const housePts = pickPoints(`${targetLordCode}${primaryHouse}`, topic.ruleFilter, 4, strictFilter);
    if (housePts.length > 0) {
      sections.push({ source: `${primaryHouse}-ஆம் பாவகாதிபதி ${targetLordName} பலன்`, points: housePts });
    } else {
      const anyHousePts = pickPoints(`${targetLordCode}${primaryHouse}`, [], 4, false);
      if (anyHousePts.length > 0) sections.push({ source: `${primaryHouse}-ஆம் பாவகாதிபதி ${targetLordName} பலன்`, points: anyHousePts });
    }
  }

  return { alpLordName, chartProofs: [...new Set(chartProofs)], afflictions: [...new Set(afflictions)], sections };
}

function formatMonthYearTamil(date) {
  return `${TAMIL_MONTHS[date.getMonth()]} ${date.getFullYear()}`;
}

function computeAlpTimingContext(profile) {
  const now = new Date();
  const padaSpan = 360.0 / 108.0; // 3.3333 deg per pada (13.33 months)
  let alpLon = typeof profile.alpLongitude === 'number' ? profile.alpLongitude : null;
  if (alpLon === null && typeof profile.alpRasiIdx === 'number') {
    const pada = Number(profile.alpPada || 1);
    alpLon = (profile.alpRasiIdx * 30.0 + ((pada - 0.5) * padaSpan)) % 360.0;
  }

  const lines = [];
  let shortSummary = '';
  if (alpLon !== null) {
    const degToNextPada = padaSpan - (alpLon % padaSpan);
    const monthsToNextPada = Math.max(1, Math.round((degToNextPada / 3.0) * 12));
    const nextPadaDate = new Date(now.getFullYear(), now.getMonth() + monthsToNextPada, 15);

    const degToNextRasi = 30.0 - (alpLon % 30.0);
    const monthsToNextRasi = Math.max(1, Math.round((degToNextRasi / 3.0) * 12));
    const nextRasiDate = new Date(now.getFullYear(), now.getMonth() + monthsToNextRasi, 15);
    const nextRasiName = RASI_NAMES[(Math.floor(alpLon / 30.0) + 1) % 12];

    shortSummary = `${formatMonthYearTamil(nextPadaDate)} வாக்கில் அடுத்த ALP பாத மாற்றம்`;
    lines.push(`Next ALP Nakshatra Pada Shift (குறுகிய கால மாற்றம்): ~${formatMonthYearTamil(nextPadaDate)} (${monthsToNextPada} மாதங்களில்)`);
    lines.push(`Next ALP Lagna Rasi Shift (${nextRasiName} லக்ன மாற்றம்): ~${formatMonthYearTamil(nextRasiDate)}`);
  }

  // Find next Jupiter (Guru) Rasi transit within next 15 months
  try {
    const yearNow = now.getUTCFullYear();
    const ayanamsa = 23.85 + (yearNow - 2000) * (50.29 / 3600.0);
    const getJuRasi = (dt) => {
      const vec = Astronomy.GeoVector('Jupiter', dt, true);
      const ecl = Astronomy.Ecliptic(vec);
      const sid = ((ecl.elon - ayanamsa) % 360 + 360) % 360;
      return Math.floor(sid / 30.0) % 12;
    };
    const curJuRasi = getJuRasi(now);
    for (let m = 1; m <= 15; m++) {
      const probe = new Date(now.getFullYear(), now.getMonth() + m, 15);
      const r = getJuRasi(probe);
      if (r !== curJuRasi) {
        const juMsg = `குரு பெயர்ச்சி (${RASI_NAMES[r]}): ~${formatMonthYearTamil(probe)}`;
        lines.push(`Next Jupiter (Guru) Transit: ${juMsg}`);
        if (!shortSummary) shortSummary = juMsg;
        break;
      }
    }
  } catch (_) {}

  return { lines, shortSummary };
}

function formatDeepChatReply(profile, topic, ctx) {
  const alpLagna = profile.alpRasiName || 'மேஷம்';
  let reply = `📌 **${topic.label} — ${alpLagna} ALP ஆய்வு:**\n`;

  if (ctx.chartProofs.length > 0) {
    reply += `🪐 *கிரக நிலை:* ${ctx.chartProofs.slice(0, 3).join(' | ')}\n\n`;
  }
  if (ctx.afflictions && ctx.afflictions.length > 0) {
    reply += `⚠️ *கவனிக்க வேண்டிய அமைப்பு:* ${ctx.afflictions.slice(0, 2).join('; ')}\n\n`;
  }

  reply += `⚡ **உங்கள் ஜாதகத்திற்கான ALP பலன்:**\n`;
  const used = new Set();
  let count = 0;
  for (const sec of ctx.sections) {
    for (const pt of sec.points) {
      if (!used.has(pt)) {
        used.add(pt);
        reply += `• ${pt}\n`;
        count++;
      }
      if (count >= 6) break;
    }
    if (count >= 6) break;
  }

  const remedy = REMEDY_BY_LORD[ctx.alpLordName] || REMEDY_BY_LORD['குரு'];
  if (ctx.timing?.shortSummary) {
    reply += `\n🗓️ **மாற்றம் ஏற்படும் காலம் (தோராயமாக):** ${ctx.timing.shortSummary} வாக்கில் சூழ்நிலைகளில் மாற்றம் தெரியத் தொடங்கும்.\n`;
  }
  reply += `\n🪔 **வழிபாடு & தீர்வு:** ${remedy}\n`;

  if (topic.ctaType === 'class') {
    reply += `\n🎓 *இதுபோல் உங்கள் ஜாதகத்தின் 12 பாவகங்களையும் துல்லியமாகக் கணிக்க Dr. S. பொதுவுடைமூர்த்தி அய்யாவின் ALP பயிற்சி வகுப்பில் இணையலாம்.*`;
  } else {
    reply += `\n✨ *விதியை மதியால் வெல்லலாம்! உங்கள் ஜாதகத்தின் முழுமையான கால அளவு (Timing) அறிய முதன்மை ALP ஜோதிடரிடம் ஆலோசனை பெறலாம்.*`;
  }
  return reply;
}

async function callGeminiIfAvailable(profile, question, topic, ctx, grahas, fallbackReply) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return { reply: fallbackReply, mode: 'deep-rule-engine' };
  }

  const grahaSummary = grahas.map((g) => {
    const flags = [];
    if (g.dignity === 'exalted' || g.dignity === 'own') flags.push('நல்ல பலம் தரும் ராசி நிலை');
    else if (g.dignity === 'debilitated') flags.push('உணர்வுரீதியான அழுத்தம் தரும் ராசி நிலை');
    if (g.isCombust) flags.push('சூரியனுடன் மிக நெருக்கமான நிலை');
    if (g.inDusthana) flags.push(`ALP ${g.houseFromAlp}-ஆம் பாவ அமைப்பு (தாமதம் அல்லது மாற்றம் தரும் பாவம்)`);
    const flagStr = flags.length ? ` [${flags.join(', ')}]` : '';
    return `${g.tamil}: ${g.rasiName} (ALP ${g.houseFromAlp}-ல், ஜென்மம் ${g.houseFromJanma}-ல்)${flagStr}`;
  }).join('\n');
  const afflictionText = ctx.afflictions && ctx.afflictions.length > 0
    ? `\nKey Chart Friction Points (MUST BE STATED HONESTLY):\n- ${ctx.afflictions.join('\n- ')}\n`
    : '';
  const timingText = ctx.timing?.lines?.length
    ? `\nCalculated Approximate Timing Milestones (for mentioning when changes occur):\n- ${ctx.timing.lines.join('\n- ')}\n`
    : '';
  const ruleText = ctx.sections.map((s) => `[${s.source}]\n- ${s.points.join('\n- ')}`).join('\n\n');

  const systemPrompt = `You are ALP ASTRA AI, an expert Akshaya Lagna Paddati (ALP) astrologer trained by Dr. S. Pothuvudaimoorthy Ayya.
Rules:
1. Respond directly in clear, natural, error-free Tamil (no typos or Malayalam/mixed characters) like a seasoned ALP astrologer on WhatsApp. Do NOT repeat "வணக்கம்" or "சுபமஸ்து". Do NOT use the phrase "ஆழமான பலன்" or the word "ஆழமான". NEVER use "மேடம்" (Madam) or "சார்" (Sir) — use only the client's name (e.g. ${profile.name || 'ஜாதகர்'}) if needed, or address respectfully without Madam/Sir.
2. STRICTLY PURE ALP TERMINOLOGY: NEVER use traditional astrology terms: "உச்சம்", "நீசம்", "ஆட்சி", "அஸ்தங்கம்", "மறைவு", "பலமாக", and NEVER use the phrases "சவால் தரும் பாவ அமைப்பு", "சவாலான ராசி நிலை", or the words "சவால்" / "சவாலான". Express planetary influences naturally using ALP house positions and plain Tamil (e.g. "ALP 12-ஆம் பாவத்தில் சனி", "விருச்சிக ராசியில் சந்திரன் சூரியனுடன் மிக நெருக்கமாக இருப்பதால்").
3. TELL THE TRUTH AS IT IS ("உள்ளதை உள்ளபடி சொல்லவும்"): Do NOT sugarcoat or falsely claim everything is great when the chart shows friction! If a relevant planet is in a sensitive/pressured placement (e.g., close to the Sun, or a house lord/karaka in ALP 6/8/12), you MUST clearly and honestly explain the friction, misunderstandings (மனஸ்தாபம் / கருத்து வேறுபாடு), emotional distance, or delays shown by the chart.
4. POLISHED & NON-SCARY TONE ("பயமுறுத்தாமல் பக்குவமாக"): State negative/difficult findings with dignity, empathy, and calm objectivity — NEVER use fatalistic, harsh, or frightening words. Always end with constructive guidance ("விதியை மதியால் வெல்லலாம்") and a practical remedy.
5. APPROXIMATE TIMING (MONTH/YEAR): Whenever your prediction mentions an upcoming change, improvement, or shift in circumstances, ALWAYS state an approximate timeframe (month and year in Tamil, e.g., "2027 மே மாத வாக்கில்") using the Calculated Approximate Timing Milestones below.
6. Always cite 1-2 specific ALP planetary placements from the user's real chart below. Keep it concise (under 230 words).`;

  const userPrompt = `Client: ${profile.name} (${profile.gender}, Age ${profile.ageYears}y)
Janma Lagna: ${profile.janmaLagnaName}
Current ALP Lagna: ${profile.alpRasiName} (${profile.alpNakName} Pada ${profile.alpPada}, Lord: ${ctx.alpLordName})

Real 9-Planet Positions (Lahiri Sidereal):
${grahaSummary}
${afflictionText}${timingText}
Question (${topic.label}): ${question}

Authentic ALP Rules for this chart:
${ruleText}

Write a truthful, balanced, polite, and insightful Tamil prediction.`;

  const modelsToTry = ['gemini-flash-lite-latest', 'gemini-flash-latest', 'gemini-3.5-flash-lite'];
  for (const model of modelsToTry) {
    try {
      const resp = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemPrompt }] },
            contents: [{ role: 'user', parts: [{ text: userPrompt }] }],
            generationConfig: {
              temperature: 0.5,
              maxOutputTokens: 4096,
            },
          }),
        }
      );
      if (resp.ok) {
        const data = await resp.json();
        const text = data?.candidates?.[0]?.content?.parts?.[0]?.text;
        if (text && text.trim()) return { reply: text.trim(), mode: `gemini-ai (${model})` };
      }
    } catch (_) {}
  }
  return { reply: fallbackReply, mode: 'deep-rule-engine' };
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', (chunk) => { body += chunk; if (body.length > 1e6) req.destroy(); });
    req.on('end', () => { try { resolve(body ? JSON.parse(body) : {}); } catch (e) { reject(e); } });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'GET' && (req.url === '/' || req.url === '/index.html')) {
    fs.readFile(INDEX_FILE, (err, data) => {
      if (err) { res.writeHead(500); res.end('Error loading index.html'); return; }
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
      res.end(data);
    });
    return;
  }

  if (req.method === 'GET' && req.url === '/api/health') {
    res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
    res.end(JSON.stringify({
      ok: true,
      setsLoaded: Object.keys(ruleBank.rules || {}).length,
      totalPoints: ruleBank.totalPoints || 0,
      ephemeris: 'astronomy-engine',
      geminiEnabled: Boolean(process.env.GEMINI_API_KEY),
    }));
    return;
  }

  if (req.method === 'POST' && req.url === '/api/chat') {
    try {
      const body = await readJsonBody(req);
      const profile = body.profile || {};
      const question = (body.question || '').trim();
      if (!question) {
        res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' });
        res.end(JSON.stringify({ error: 'கேள்வியை உள்ளிடவும்.' }));
        return;
      }

      const alpIdx = Number(profile.alpRasiIdx ?? 0);
      const janmaIdx = Number(profile.janmaLagnaIdx ?? 0);
      const grahas = computeGrahaPlacements(profile.birthIso, alpIdx, janmaIdx);
      const topic = detectTopic(question);
      const ctx = buildDeepRuleContext(profile, topic, grahas);
      ctx.timing = computeAlpTimingContext(profile);
      const fallbackReply = formatDeepChatReply(profile, topic, ctx);
      const result = await callGeminiIfAvailable(profile, question, topic, ctx, grahas, fallbackReply);

      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(JSON.stringify({
        paywall: false,
        topic: topic.label,
        ctaType: topic.ctaType,
        mode: result.mode,
        grahas: grahas.map((g) => ({ name: g.tamil, rasi: g.rasiName, houseFromAlp: g.houseFromAlp })),
        reply: result.reply,
      }));
    } catch (err) {
      res.writeHead(500, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(JSON.stringify({ error: 'Server error' }));
    }
    return;
  }

  res.writeHead(404, { 'Content-Type': 'text/plain' });
  res.end('Not found');
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`ALP ASTRA AI Server running at http://0.0.0.0:${PORT}`);
});
