import 'package:alp_engine/alp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AlpAstraEngine & PromptBuilder Tests', () {
    const engine = AlpAstraEngine();

    test('computes complete profile and verifies ALP progression geometry', () {
      // Sample: Native born 15-May-1994, 06:15 AM
      // Janma Lagna ~ 52.5° (Rishaba, Krittika pada 2)
      // Moon ~ 72.0° (Mithuna, Ardra pada 2)
      final birthDateTime = DateTime(1994, 5, 15, 6, 15);
      final eventDateTime = DateTime(2026, 5, 15, 12, 0); // 32 years later
      const birthLagna = 52.5;
      const moonLongitude = 72.0;

      final grahas = <String, double>{
        'சூரியன்': 30.5,   // Rishaba
        'சந்திரன்': 72.0,   // Mithuna
        'செவ்வாய்': 15.0,  // Mesha
        'புதன்': 45.0,     // Rishaba
        'குரு': 195.0,     // Thula
        'சுக்கிரன்': 65.0,  // Mithuna
        'சனி': 315.0,      // Kumbha
        'ராகு': 215.0,     // Vrischika
        'கேது': 35.0,      // Rishaba
      };

      final profile = engine.computeProfile(
        clientName: 'கார்த்திக்',
        gender: 'ஆண்',
        birthDateTime: birthDateTime,
        birthPlace: 'சென்னை',
        birthLagnaLongitude: birthLagna,
        moonLongitude: moonLongitude,
        eventDateTime: eventDateTime,
        currentMahadasha: 'குரு',
        currentAntardasha: 'புதன்',
        grahaLongitudes: grahas,
      );

      // Verify basic native facts
      expect(profile.clientName, 'கார்த்திக்');
      expect(profile.gender, 'ஆண்');
      expect(profile.currentAgeYears, 32);
      expect(profile.janmaLagnaRasi, 'ரிஷபம்');
      expect(profile.janmaRasi, 'மிதுனம்');

      // 32 years: 0-10 Rishaba, 10-20 Mithuna, 20-30 Kataka, 30-40 Simha
      expect(profile.alpLagnaRasi, 'சிம்மம்');
      expect(profile.alpLagnaLord, 'சூரியன்');

      // Verify Graha house calculations relative to Janma and ALP Lagna
      // Rishaba is sign 1; Simha is sign 4.
      // Mesha (Mars, sign 0): from Rishaba = 12th house; from Simha = 9th house!
      final mars = profile.grahaPlacements.firstWhere((p) => p.grahaName == 'செவ்வாய்');
      expect(mars.houseFromJanma, 12);
      expect(mars.houseFromAlp, 9);

      // Thula (Jupiter, sign 6): from Rishaba = 6th house; from Simha = 3rd house!
      final jupiter = profile.grahaPlacements.firstWhere((p) => p.grahaName == 'குரு');
      expect(jupiter.houseFromJanma, 6);
      expect(jupiter.houseFromAlp, 3);
    });

    test('generates hardened Tamil prompt without forbidden phrases', () {
      final birthDateTime = DateTime(1994, 5, 15, 6, 15);
      final eventDateTime = DateTime(2026, 5, 15, 12, 0);

      final prompt = engine.generatePrompt(
        clientName: 'கார்த்திக்',
        gender: 'ஆண்',
        birthDateTime: birthDateTime,
        birthPlace: 'சென்னை',
        birthLagnaLongitude: 52.5,
        moonLongitude: 72.0,
        eventDateTime: eventDateTime,
        currentMahadasha: 'குரு',
        currentAntardasha: 'புதன்',
        grahaLongitudes: const {
          'சூரியன்': 30.5,
          'சந்திரன்': 72.0,
        },
      );

      // System instruction checks
      expect(AlpAstraPromptBuilder.systemInstruction, contains('ALP ASTRA AI'));
      expect(AlpAstraPromptBuilder.systemInstruction, contains('சுபமஸ்து! அக்ஷய லக்ன பத்ததி (ALP ASTRA AI) வழிகாட்டுதல் அறிக்கை'));
      expect(AlpAstraPromptBuilder.systemInstruction, isNot(contains('ஜெய் குருதேவ்')));

      // Prompt payload checks
      expect(prompt, contains('கார்த்திக்'));
      expect(prompt, contains('சென்னை'));
      expect(prompt, contains('32 வயது'));
      expect(prompt, contains('சிம்மம்'));
      expect(prompt, contains('குரு தசை - புதன் புக்தி'));
    });
  });
}
