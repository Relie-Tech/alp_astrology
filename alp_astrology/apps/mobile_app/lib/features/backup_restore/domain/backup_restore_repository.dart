import 'dart:ui';

/// Result of uploading a backup to Google Drive.
class BackupUploadResult {
  const BackupUploadResult({
    required this.clientCount,
    required this.fileId,
    required this.fileName,
  });

  final int clientCount;
  final String fileId;
  final String fileName;
}

/// Result of restoring clients from Google Drive or local file.
class BackupRestoreResult {
  const BackupRestoreResult({
    required this.restoredCount,
    required this.createdAt,
    required this.fileName,
  });

  final int restoredCount;
  final DateTime createdAt;
  final String fileName;
}

/// Backs up and restores all horoscope client profiles via Google Drive or local JSON export.
abstract class BackupRestoreRepository {
  /// Uploads (or updates) the Drive backup file.
  Future<BackupUploadResult> backupToGoogleDrive();

  /// Downloads the latest ALP backup from Drive and merges into local DB.
  Future<BackupRestoreResult> restoreFromGoogleDrive();

  /// Exports all clients to a formatted JSON string.
  Future<String> exportBackupJson();

  /// Exports all clients to a JSON file and presents the system share sheet.
  Future<int> shareBackupFile({Rect? sharePositionOrigin});

  /// Restores clients and preferences from a JSON payload.
  Future<BackupRestoreResult> restoreFromJson(String jsonBody);

  /// Signs out of the Google account used for Drive backup.
  Future<void> signOutGoogle();
}
