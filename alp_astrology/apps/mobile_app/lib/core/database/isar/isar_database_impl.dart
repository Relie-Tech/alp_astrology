import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Flutter Isar database opener for local persistence.
class IsarDatabaseImpl implements IsarDatabase {
  Isar? _instance;

  @override
  List<CollectionSchema> get schemas => <CollectionSchema>[
        ClientCollectionSchema,
        HoroscopeCollectionSchema,
        HoroscopeNotesCollectionSchema,
        ReportCollectionSchema,
        LicenseCollectionSchema,
        LocationCollectionSchema,
      ];

  @override
  Future<Isar> open() async {
    final existing = Isar.getInstance('alp_astrology');
    if (existing != null && existing.isOpen) {
      _instance = existing;
      return _instance!;
    }
    if (_instance != null && _instance!.isOpen) {
      return _instance!;
    }

    String dirPath = '';
    if (!kIsWeb) {
      final directory = await getApplicationDocumentsDirectory();
      dirPath = directory.path;
    }
    
    _instance = await Isar.open(
      schemas,
      directory: dirPath,
      name: 'alp_astrology',
    );
    return _instance!;
  }

  /// Closes the database instance.
  Future<void> close() async {
    if (_instance?.isOpen ?? false) {
      await _instance!.close();
    }
    _instance = null;
  }
}
