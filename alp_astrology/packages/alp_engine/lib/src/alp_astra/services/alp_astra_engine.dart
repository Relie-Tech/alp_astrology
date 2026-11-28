import '../../utils/nakshatra_resolver.dart';
import '../models/alp_astra_profile.dart';
import 'alp_astra_prompt_builder.dart';
import '../../services/alp_progression_service.dart';
import '../../services/age_calculation_service.dart';

/// Core orchestrator for the ALP ASTRA AI prediction engine.
///
/// Computes the complete astrological profile (Janma + active ALP progression)
/// and builds hardened, ready-to-run AI prompts.
class AlpAstraEngine {
  const AlpAstraEngine({
    this.promptBuilder = const AlpAstraPromptBuilder(),
    this.ageService = const AgeCalculationService(),
  });

  final AlpAstraPromptBuilder promptBuilder;
  final AgeCalculationService ageService;

  static const List<String> rasiTamilNames = <String>[
    'மேஷம்',
    'ரிஷபம்',
    'மிதுனம்',
    'கடகம்',
    'சிம்மம்',
    'கன்னி',
    'துலாம்',
    'விருச்சிகம்',
    'தனுசு',
    'மகரம்',
    'கும்பம்',
    'மீனம்',
  ];

  static const List<String> rasiLordsTamil = <String>[
    'செவ்வாய்', // மேஷம்
    'சுக்கிரன்', // ரிஷபம்
    'புதன்',    // மிதுனம்
    'சந்திரன்',  // கடகம்
    'சூரியன்',   // சிம்மம்
    'புதன்',    // கன்னி
    'சுக்கிரன்', // துலாம்
    'செவ்வாய்', // விருச்சிகம்
    'குரு',      // தனுசு
    'சனி',      // மகரம்
    'சனி',      // கும்பம்
    'குரு',      // மீனம்
  ];

  /// Computes the [AlpAstraProfile] from raw birth inputs and astronomical longitudes.
  AlpAstraProfile computeProfile({
    required String clientName,
    required String gender,
    required DateTime birthDateTime,
    required String birthPlace,
    required double birthLagnaLongitude,
    required double moonLongitude,
    required DateTime eventDateTime,
    required String currentMahadasha,
    required String currentAntardasha,
    required Map<String, double> grahaLongitudes,
    Map<String, bool> retrogradeMap = const <String, bool>{},
  }) {
    // 1. Age calculation
    final age = ageService.calculate(
      birthDateTime: birthDateTime,
      currentDateTime: eventDateTime,
    );

    // 2. Janma Lagna details
    final janmaLagnaRasiIndex = (birthLagnaLongitude / 30.0).floor() % 12;
    final janmaLagnaNak = NakshatraResolver.resolve(birthLagnaLongitude);
    final janmaLagnaLord = rasiLordsTamil[janmaLagnaRasiIndex];

    // 3. Janma Moon (Rasi & Star) details
    final moonRasiIndex = (moonLongitude / 30.0).floor() % 12;
    final moonNak = NakshatraResolver.resolve(moonLongitude);

    // 4. Progressed ALP Lagna calculation
    final alpCurrentLongitude = AlpProgressionService.alpLongitudeAt(
      birthLagnaLongitude: birthLagnaLongitude,
      birthDateTime: birthDateTime,
      moment: eventDateTime,
    );
    final alpLagnaRasiIndex = (alpCurrentLongitude / 30.0).floor() % 12;
    final alpDegreeInSign = alpCurrentLongitude % 30.0;
    final alpNak = NakshatraResolver.resolve(alpCurrentLongitude);
    final alpLagnaLord = rasiLordsTamil[alpLagnaRasiIndex];

    // 5. Compute Graha placements relative to Janma Lagna and ALP Lagna
    final placements = <AlpAstraGrahaPlacement>[];
    grahaLongitudes.forEach((grahaName, longitude) {
      final grahaRasiIndex = (longitude / 30.0).floor() % 12;
      final houseFromJanma = ((grahaRasiIndex - janmaLagnaRasiIndex + 12) % 12) + 1;
      final houseFromAlp = ((grahaRasiIndex - alpLagnaRasiIndex + 12) % 12) + 1;
      final isRetrograde = retrogradeMap[grahaName] ?? false;

      placements.add(
        AlpAstraGrahaPlacement(
          grahaName: grahaName,
          rasiName: rasiTamilNames[grahaRasiIndex],
          houseFromJanma: houseFromJanma,
          houseFromAlp: houseFromAlp,
          isRetrograde: isRetrograde,
        ),
      );
    });

    return AlpAstraProfile(
      clientName: clientName,
      gender: gender,
      birthDateTime: birthDateTime,
      birthPlace: birthPlace,
      eventDateTime: eventDateTime,
      currentAgeYears: age.years,
      currentAgeMonths: age.months,
      janmaLagnaRasi: rasiTamilNames[janmaLagnaRasiIndex],
      janmaLagnaNakshatra: alpNakshatraTamil(janmaLagnaNak.name),
      janmaLagnaPada: janmaLagnaNak.pada,
      janmaLagnaLord: janmaLagnaLord,
      janmaRasi: rasiTamilNames[moonRasiIndex],
      janmaNakshatra: alpNakshatraTamil(moonNak.name),
      janmaPada: moonNak.pada,
      alpLagnaRasi: rasiTamilNames[alpLagnaRasiIndex],
      alpLagnaDegreeInSign: alpDegreeInSign,
      alpLagnaNakshatra: alpNakshatraTamil(alpNak.name),
      alpLagnaPada: alpNak.pada,
      alpLagnaLord: alpLagnaLord,
      alpLagnaSubLord: alpLagnaLord,
      currentMahadasha: currentMahadasha,
      currentAntardasha: currentAntardasha,
      grahaPlacements: placements,
    );
  }

  /// Generates the complete prompt payload for direct LLM execution.
  String generatePrompt({
    required String clientName,
    required String gender,
    required DateTime birthDateTime,
    required String birthPlace,
    required double birthLagnaLongitude,
    required double moonLongitude,
    required DateTime eventDateTime,
    required String currentMahadasha,
    required String currentAntardasha,
    required Map<String, double> grahaLongitudes,
    Map<String, bool> retrogradeMap = const <String, bool>{},
  }) {
    final profile = computeProfile(
      clientName: clientName,
      gender: gender,
      birthDateTime: birthDateTime,
      birthPlace: birthPlace,
      birthLagnaLongitude: birthLagnaLongitude,
      moonLongitude: moonLongitude,
      eventDateTime: eventDateTime,
      currentMahadasha: currentMahadasha,
      currentAntardasha: currentAntardasha,
      grahaLongitudes: grahaLongitudes,
      retrogradeMap: retrogradeMap,
    );

    return promptBuilder.buildPrompt(profile);
  }

  /// Maps English standard transliterated nakshatra names to clean Tamil script.
  static String alpNakshatraTamil(String englishName) {
    const map = <String, String>{
      'Ashwini': 'அஸ்வினி',
      'Bharani': 'பரணி',
      'Krittika': 'கார்த்திகை',
      'Rohini': 'ரோகிணி',
      'Mrigashira': 'மிருகசீரிஷம்',
      'Ardra': 'திருவாதிரை',
      'Punarvasu': 'புனர்பூசம்',
      'Pushya': 'பூசம்',
      'Ashlesha': 'ஆயில்யம்',
      'Magha': 'மகம்',
      'Purva Phalguni': 'பூரம்',
      'Uttara Phalguni': 'உத்திரம்',
      'Hasta': 'அஸ்தம்',
      'Chitra': 'சித்திரை',
      'Swati': 'சுவாதி',
      'Vishakha': 'விசாகம்',
      'Anuradha': 'அனுஷம்',
      'Jyeshtha': 'கேட்டை',
      'Mula': 'மூலம்',
      'Purva Ashadha': 'பூராடம்',
      'Uttara Ashadha': 'உத்திராடம்',
      'Shravana': 'திருவோணம்',
      'Dhanishta': 'அவிட்டம்',
      'Shatabhisha': 'சதயம்',
      'Purva Bhadrapada': 'பூரட்டாதி',
      'Uttara Bhadrapada': 'உத்திரட்டாதி',
      'Revati': 'ரேவதி',
    };
    return map[englishName] ?? englishName;
  }
}
