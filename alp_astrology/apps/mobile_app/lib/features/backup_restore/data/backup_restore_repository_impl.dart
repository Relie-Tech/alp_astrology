import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../client_management/domain/client_management_repository.dart';
import '../../settings/presentation/controllers/app_calculation_preferences_controller.dart';
import '../domain/backup_restore_repository.dart';
import '../domain/horoscope_backup_payload.dart';
import 'google_drive_backup_client.dart';

/// Backup and restore of all client horoscope profiles via Google Drive and local JSON export.
class BackupRestoreRepositoryImpl implements BackupRestoreRepository {
  BackupRestoreRepositoryImpl({
    required this.clientRepository,
    GoogleDriveBackupClient? driveClient,
  }) : _driveClient = driveClient ?? GoogleDriveBackupClient();

  final ClientManagementRepository clientRepository;
  final GoogleDriveBackupClient _driveClient;

  @override
  Future<String> exportBackupJson() async {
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
    return const JsonEncoder.withIndent('  ').convert(payload.toJson());
  }

  @override
  Future<int> shareBackupFile({Rect? sharePositionOrigin}) async {
    final jsonStr = await exportBackupJson();
    final clients = await clientRepository.getClients();
    final dir = await getTemporaryDirectory();
    final nowStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${dir.path}/ALP_Clients_Backup_$nowStr.json');
    await file.writeAsString(jsonStr);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json', name: 'ALP_Clients_Backup.json')],
      subject: 'ALP Astrology Client Backup ($nowStr)',
      sharePositionOrigin: sharePositionOrigin,
    );
    return clients.length;
  }

  @override
  Future<BackupRestoreResult> restoreFromJson(String jsonBody) async {
    final decoded = jsonDecode(jsonBody);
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
      fileName: 'Local Backup File',
    );
  }

  @override
  Future<BackupUploadResult> backupToGoogleDrive() async {
    final jsonBody = await exportBackupJson();
    final clients = await clientRepository.getClients();
    final fileId = await _driveClient.uploadJson(jsonBody);
    return BackupUploadResult(
      clientCount: clients.length,
      fileId: fileId,
      fileName: _driveClient.backupFileName,
    );
  }

  @override
  Future<BackupRestoreResult> restoreFromGoogleDrive() async {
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
