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

/// Result of restoring clients from Google Drive.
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

/// Backs up and restores all horoscope client profiles via Google Drive.
abstract class BackupRestoreRepository {
  /// Uploads (or updates) the Drive backup file. Paid unlock required.
  Future<BackupUploadResult> backupToGoogleDrive();

  /// Downloads the latest ALP backup from Drive and merges into local DB.
  Future<BackupRestoreResult> restoreFromGoogleDrive();

  /// Signs out of the Google account used for Drive backup.
  Future<void> signOutGoogle();
}
