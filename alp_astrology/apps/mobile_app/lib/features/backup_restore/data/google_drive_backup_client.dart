import 'dart:convert';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

/// Google Drive file I/O for ALP horoscope backups (`drive.file` scope).
class GoogleDriveBackupClient {
  GoogleDriveBackupClient({
    GoogleSignIn? googleSignIn,
    this.backupFileName = defaultBackupFileName,
  }) : _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: <String>[drive.DriveApi.driveFileScope],
              serverClientId: _serverClientIdOrNull,
            );

  static const String defaultBackupFileName =
      'ALP_Astrology_Clients_Backup.json';

  /// Optional web OAuth client id: `--dart-define=ALP_GOOGLE_SERVER_CLIENT_ID=...`
  static const String _serverClientIdDefine =
      String.fromEnvironment('ALP_GOOGLE_SERVER_CLIENT_ID');

  static String? get _serverClientIdOrNull {
    final value = _serverClientIdDefine.trim();
    return value.isEmpty ? null : value;
  }

  final GoogleSignIn _googleSignIn;
  final String backupFileName;

  Future<drive.DriveApi> _driveApi() async {
    var account = _googleSignIn.currentUser;
    account ??= await _googleSignIn.signInSilently();
    account ??= await _googleSignIn.signIn();
    if (account == null) {
      throw StateError('Google Sign-In cancelled.');
    }

    final granted = await _googleSignIn.requestScopes(
      <String>[drive.DriveApi.driveFileScope],
    );
    if (!granted) {
      throw StateError('Google Drive permission was denied.');
    }

    final client = await _googleSignIn.authenticatedClient();
    if (client == null) {
      throw StateError(
        'Could not authorize Google Drive. '
        'Add an OAuth client for package com.relietech.alp in Google Cloud Console.',
      );
    }
    return drive.DriveApi(client);
  }

  /// Creates or updates the app backup JSON file; returns Drive file id.
  Future<String> uploadJson(String jsonBody) async {
    final api = await _driveApi();
    final bytes = utf8.encode(jsonBody);
    final media = drive.Media(
      Stream<List<int>>.fromIterable(<List<int>>[bytes]),
      bytes.length,
      contentType: 'application/json',
    );

    final existingId = await _findBackupFileId(api);
    if (existingId != null) {
      final updated = await api.files.update(
        drive.File()..name = backupFileName,
        existingId,
        uploadMedia: media,
      );
      return updated.id ?? existingId;
    }

    final created = await api.files.create(
      drive.File()
        ..name = backupFileName
        ..mimeType = 'application/json',
      uploadMedia: media,
    );
    final id = created.id;
    if (id == null || id.isEmpty) {
      throw StateError('Drive upload succeeded but returned no file id.');
    }
    return id;
  }

  /// Downloads the latest matching backup JSON as a UTF-8 string.
  Future<({String fileId, String fileName, String jsonBody})> downloadJson() async {
    final api = await _driveApi();
    final fileId = await _findBackupFileId(api);
    if (fileId == null) {
      throw StateError(
        'No backup found on Google Drive ($backupFileName).',
      );
    }

    final media = await api.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;

    final chunks = <List<int>>[];
    await for (final chunk in media.stream) {
      chunks.add(chunk);
    }
    final bytes = chunks.expand((e) => e).toList(growable: false);
    return (
      fileId: fileId,
      fileName: backupFileName,
      jsonBody: utf8.decode(bytes),
    );
  }

  Future<void> signOut() => _googleSignIn.signOut();

  Future<String?> _findBackupFileId(drive.DriveApi api) async {
    final listed = await api.files.list(
      q: "name = '$backupFileName' and trashed = false",
      spaces: 'drive',
      $fields: 'files(id, name, modifiedTime)',
      orderBy: 'modifiedTime desc',
      pageSize: 5,
    );
    final files = listed.files;
    if (files == null || files.isEmpty) {
      return null;
    }
    return files.first.id;
  }
}
