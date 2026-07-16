import 'dart:convert';

import '../../client_management/domain/client_management_repository.dart';
import '../../licensing/presentation/controllers/app_license_controller.dart';
import '../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../domain/backup_restore_repository.dart';
import '../domain/horoscope_backup_payload.dart';
import 'google_drive_backup_client.dart';

/// Paid-only Google Drive backup/restore of all client horoscope profiles.
class BackupRestoreRepositoryImpl implements BackupRestoreRepository {
  BackupRestoreRepositoryImpl({
    required this.clientRepository,
    GoogleDriveBackupClient? driveClient,
  }) : _driveClient = driveClient ?? GoogleDriveBackupClient();

  final ClientManagementRepository clientRepository;
  final GoogleDriveBackupClient _driveClient;

  void _ensurePaid() {
    if (!isPaidVersionNotifier.value) {
      throw StateError('Google Drive backup is available in the paid version only.');
    }
  }

  @override
  Future<BackupUploadResult> backupToGoogleDrive() async {
    _ensurePaid();
    final clients = await clientRepository.getClients();
    final payload = HoroscopeBackupPayload(
      version: HoroscopeBackupPayload.currentVersion,
      createdAt: DateTime.now(),
      clients: clients,
      preferences: <String, String>{
        'ayanamsa': ayanamsaPreferenceNotifier.value,
        'bhavaStyle': bhavaStyleNotifier.value,
        'horaFormula': horaFormulaNotifier.value,
        'sunriseMethod': sunriseMethodNotifier.value,
        'lunarNode': lunarNodeNotifier.value,
      },
    );

    final jsonBody = const JsonEncoder.withIndent('  ').convert(payload.toJson());
    final fileId = await _driveClient.uploadJson(jsonBody);
    return BackupUploadResult(
      clientCount: clients.length,
      fileId: fileId,
      fileName: _driveClient.backupFileName,
    );
  }

  @override
  Future<BackupRestoreResult> restoreFromGoogleDrive() async {
    _ensurePaid();
    final downloaded = await _driveClient.downloadJson();
    final decoded = jsonDecode(downloaded.jsonBody);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup file is not a valid JSON object.');
    }

    final payload = HoroscopeBackupPayload.fromJson(decoded);
    if (payload.clients.isEmpty) {
      throw StateError('Backup file contains no clients.');
    }

    for (final client in payload.clients) {
      await clientRepository.upsertClient(client);
    }

    await _applyPreferences(payload.preferences);

    return BackupRestoreResult(
      restoredCount: payload.clients.length,
      createdAt: payload.createdAt,
      fileName: downloaded.fileName,
    );
  }

  @override
  Future<void> signOutGoogle() => _driveClient.signOut();

  Future<void> _applyPreferences(Map<String, String> preferences) async {
    final ayanamsa = preferences['ayanamsa'];
    if (ayanamsa != null && ayanamsa.isNotEmpty) {
      await setAyanamsaPreference(ayanamsa);
    }
    final bhava = preferences['bhavaStyle'];
    if (bhava != null && bhava.isNotEmpty) {
      await setBhavaStyle(bhava);
    }
    final hora = preferences['horaFormula'];
    if (hora != null && hora.isNotEmpty) {
      await setHoraFormula(hora);
    }
    final sunrise = preferences['sunriseMethod'];
    if (sunrise != null && sunrise.isNotEmpty) {
      await setSunriseMethod(sunrise);
    }
    final lunar = preferences['lunarNode'];
    if (lunar != null && lunar.isNotEmpty) {
      await setLunarNodeCalculation(lunar);
    }
  }
}
