import 'package:alp_licensing/alp_licensing.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class TrainingLicenseState {
  const TrainingLicenseState();
}

class UnlicensedTrainingState extends TrainingLicenseState {
  const UnlicensedTrainingState();
}

class ActiveTrainingState extends TrainingLicenseState {
  const ActiveTrainingState({
    required this.email,
    required this.token,
    required this.daysRemaining,
    required this.expiresAt,
  });

  final String email;
  final SignedUnlockToken token;
  final int daysRemaining;
  final DateTime expiresAt;
}

class ExpiredTrainingState extends TrainingLicenseState {
  const ExpiredTrainingState({
    required this.email,
    required this.expiredAt,
  });

  final String email;
  final DateTime expiredAt;
}

class TrainingLicenseService {
  TrainingLicenseService(this._prefs);

  final SharedPreferences _prefs;

  static const String _prefTokenKey = 'alp_training_license_token';
  static const String _prefEmailKey = 'alp_training_license_email';

  static Future<TrainingLicenseService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return TrainingLicenseService(prefs);
  }

  /// Evaluates current saved training license state.
  Future<TrainingLicenseState> getCurrentState() async {
    final tokenStr = _prefs.getString(_prefTokenKey);
    final email = _prefs.getString(_prefEmailKey);

    if (tokenStr == null || email == null || tokenStr.isEmpty || email.isEmpty) {
      return const UnlicensedTrainingState();
    }

    try {
      final token = await SignedUnlockCodec.decodeUnlockCode(tokenStr);
      
      // Verify email match
      if (token.email.toLowerCase() != email.toLowerCase()) {
        return const UnlicensedTrainingState();
      }

      // Verify product is a training plan (e.g. TRN90Day)
      if (!token.toLicenseRequest().isTrainingPlan) {
        return const UnlicensedTrainingState();
      }

      final now = DateTime.now().toUtc();
      if (!token.expiresAt.isAfter(now)) {
        return ExpiredTrainingState(
          email: token.email,
          expiredAt: token.expiresAt,
        );
      }

      final daysRemaining = token.expiresAt.difference(now).inDays;
      return ActiveTrainingState(
        email: token.email,
        token: token,
        daysRemaining: daysRemaining < 0 ? 0 : daysRemaining,
        expiresAt: token.expiresAt,
      );
    } catch (_) {
      return const UnlicensedTrainingState();
    }
  }

  /// Validates and activates a training key entered by student.
  Future<ActiveTrainingState> activateKey({
    required String email,
    required String key,
  }) async {
    final cleanedEmail = email.trim().toLowerCase();
    final cleanedKey = key.trim();

    if (!cleanedEmail.contains('@') || !cleanedEmail.contains('.')) {
      throw const FormatException('சரியான மின்னஞ்சல் (Email) முகவரியை உள்ளிடவும்.');
    }
    if (cleanedKey.isEmpty) {
      throw const FormatException('அனுமதி சாவி (Access Key) காலியாக உள்ளது.');
    }

    final token = await SignedUnlockCodec.decodeUnlockCode(cleanedKey);

    if (token.email.toLowerCase() != cleanedEmail) {
      throw const FormatException(
        'இந்த சாவி நீங்கள் உள்ளிட்ட மின்னஞ்சல் முகவரிக்குரியது அல்ல.',
      );
    }

    if (!token.toLicenseRequest().isTrainingPlan) {
      throw const FormatException(
        'இது பயிற்சி பாடங்களுக்கான சாவி அல்ல. பயிற்சி சாவியை உள்ளிடவும்.',
      );
    }

    final now = DateTime.now().toUtc();
    if (!token.expiresAt.isAfter(now)) {
      throw const FormatException(
        'மன்னிக்கவும், இந்த சாவியின் 90-நாள் காலக்கெடு ஏற்கனவே முடிவடைந்துவிட்டது.',
      );
    }

    // Save in preferences
    await _prefs.setString(_prefTokenKey, cleanedKey);
    await _prefs.setString(_prefEmailKey, cleanedEmail);

    final daysRemaining = token.expiresAt.difference(now).inDays;
    return ActiveTrainingState(
      email: cleanedEmail,
      token: token,
      daysRemaining: daysRemaining,
      expiresAt: token.expiresAt,
    );
  }

  /// Deactivates or clears current training key (e.g. for re-login or reset).
  Future<void> clearLicense() async {
    await _prefs.remove(_prefTokenKey);
    await _prefs.remove(_prefEmailKey);
  }
}
