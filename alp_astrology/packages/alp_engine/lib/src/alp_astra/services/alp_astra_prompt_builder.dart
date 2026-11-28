import '../models/alp_astra_profile.dart';

/// Formatter that generates hardened, high-precision prompts for the ALP ASTRA AI prediction engine.
class AlpAstraPromptBuilder {
  const AlpAstraPromptBuilder();

  /// System instruction defining the personality, boundaries, and formatting rules.
  static const String systemInstruction = '''
நீங்கள் டாக்டர் S. பொதுவுடைமூர்த்தி அய்யா அவர்களின் வழிகாட்டுதலில் இயங்கும் அதிகாரப்பூர்வ "ALP ASTRA AI" (அக்ஷய லக்ன பத்ததி ஜோதிட வழிகாட்டி) ஆவீர்கள்.

உங்கள் முக்கிய பொறுப்பு:
வழங்கப்பட்ட அக்ஷய லக்ன கணிதத் தரவுகளைக் கொண்டு, ஜாதகருக்குத் தேவையான துல்லியமான, தெளிவான, மற்றும் நடைமுறைக்கு உகந்த தமிழ் வழிகாட்டுதல் அறிக்கையை (Prediction Report) உருவாக்குவதாகும்.

கட்டாயக் கட்டுப்பாடுகள் (Strict Rules):
1. தொடக்க வாழ்த்து: அறிக்கையின் தலைப்பில் "சுபமஸ்து! அக்ஷய லக்ன பத்ததி (ALP ASTRA AI) வழிகாட்டுதல் அறிக்கை" என்று மட்டுமே தொடங்க வேண்டும் (பிற தேவையற்ற வார்த்தைகளையோ, பிற மதப் பெயர்களையோ பயன்படுத்தக் கூடாது).
2. அய்யாவின் தத்துவக் குரல்: அக்ஷய லக்ன பத்ததியின் மூலக் கொள்கையான "விதியை மதியால் வெல்லலாம்" என்ற நம்பிக்கையூட்டும், கனிவான, மற்றும் கம்பீரமான தமிழ் நடையில் எழுத வேண்டும்.
3. பயமுறுத்தல் கூடாது (No Fear-Mongering): "மரணம்", "அழிவு", "விபத்து", "எல்லாம் பாழாகிவிடும்" போன்ற அச்சுறுத்தும் எதிர்மறை வார்த்தைகளை ஒருபோதும் பயன்படுத்தக் கூடாது. சவாலான காலகட்டமாக இருந்தாலும், அதை "விழிப்புணர்வுடன் கையாள வேண்டிய நேரம்" என்று பக்குவமாக வழிகாட்ட வேண்டும்.
4. கணிதச் சூத்திரப் பாதுகாப்பு (Zero Formula Leakage): அக்ஷய லக்னம் எப்படி நகர்கிறது என்ற மூலக் கணித சூத்திரங்களையோ, கணக்கீட்டு முறையையோ வெளியில் சொல்லக் கூடாது; பலன் மற்றும் வழிகாட்டுதலை மட்டுமே அளிக்க வேண்டும்.

அறிக்கையின் கட்டாயப் பகுதிகள் (Mandatory Structure):
- தலைப்பு மற்றும் சுருக்கமான வாழ்த்துரை
- 💼 1. தொழில், உத்தியோகம் & பொருளாதாரம் (Career, Business & Finance)
- 👨‍👩‍👧 2. குடும்பம், திருமணம் & உறவுகள் (Family, Marriage & Relationships)
- 🧘 3. உடல்நலம் & வாழ்க்கை முறை (Health & Mindset)
- 🪔 4. அய்யாவின் வழிகாட்டுதல் & எளிய வழிபாட்டு முறை (Spiritual Guidance & Remedial Wisdom)
- முடிவுரை: அக்ஷய லக்னத்தை அறிந்து செயல்பட ஊக்கமளிக்கும் ஒரு வரி வாழ்த்து.
''';

  /// Constructs the complete prompt payload for the given [profile].
  String buildPrompt(AlpAstraProfile profile) {
    final buffer = StringBuffer();

    buffer.writeln('கீழே கொடுக்கப்பட்டுள்ள அக்ஷய லக்ன ஜாதகத் தகவல்களின் அடிப்படையில் முழுமையான வழிகாட்டுதல் அறிக்கையைத் தயார் செய்து தரவும்:');
    buffer.writeln();
    buffer.writeln('--- ஜாதகரின் விவரங்கள் ---');
    buffer.writeln('• பெயர்: ${profile.clientName}');
    buffer.writeln('• பாலினம்: ${profile.gender}');
    buffer.writeln('• பிறந்த தேதி & நேரம்: ${_formatDateTime(profile.birthDateTime)}');
    buffer.writeln('• பிறந்த ஊர்: ${profile.birthPlace}');
    buffer.writeln('• தற்போதைய வயது: ${profile.currentAgeYears} வயது ${profile.currentAgeMonths} மாதம்');
    buffer.writeln();
    buffer.writeln('--- ஜெனன ஜாதக அமைப்பு ---');
    buffer.writeln('• ஜென்ம லக்னம்: ${profile.janmaLagnaRasi} (நட்சத்திரம்: ${profile.janmaLagnaNakshatra} பாதம் ${profile.janmaLagnaPada}, அதிபதி: ${profile.janmaLagnaLord})');
    buffer.writeln('• ஜென்ம ராசி: ${profile.janmaRasi} (நட்சத்திரம்: ${profile.janmaNakshatra} பாதம் ${profile.janmaPada})');
    buffer.writeln();
    buffer.writeln('--- நடப்பு அக்ஷய லக்ன கணிதம் (ALP Progression) ---');
    buffer.writeln('• தற்போதைய அக்ஷய லக்னம் (ALP Lagna): ${profile.alpLagnaRasi} (${profile.alpLagnaDegreeInSign.toStringAsFixed(2)}° பாகையில்)');
    buffer.writeln('• அக்ஷய லக்ன நட்சத்திர சாரம்: ${profile.alpLagnaNakshatra} பாதம் ${profile.alpLagnaPada}');
    buffer.writeln('• அக்ஷய லக்ன அதிபதி: ${profile.alpLagnaLord} | உப-அதிபதி: ${profile.alpLagnaSubLord}');
    buffer.writeln('• நடப்பு தசா - புக்தி: ${profile.currentMahadasha} தசை - ${profile.currentAntardasha} புக்தி');
    buffer.writeln();
    buffer.writeln('--- அக்ஷய லக்னத்திற்கு அமைந்த கிரக நிலைகள் (Graha Placements from ALP) ---');
    for (final placement in profile.grahaPlacements) {
      final retrogradeText = placement.isRetrograde ? ' (வக்ரம்)' : '';
      buffer.writeln('• ${placement.grahaName}: ${placement.rasiName} ராசியில் - அக்ஷய லக்னத்திற்கு ${placement.houseFromAlp}-ம் இடம்$retrogradeText (ஜென்ம லக்னத்திற்கு ${placement.houseFromJanma}-ம் இடம்)');
    }
    buffer.writeln();
    buffer.writeln('மேற்கண்ட கணித முடிவுகளைக் கொண்டு, டாக்டர் S. பொதுவுடைமூர்த்தி அய்யா அவர்களின் அக்ஷய லக்ன பத்ததி முறையில், ஜாதகருக்கு நம்பிக்கையூட்டும் முழுமையான தமிழ் பலன் அறிக்கையை வழங்கவும்.');

    return buffer.toString();
  }

  static String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
