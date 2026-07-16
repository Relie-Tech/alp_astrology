import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';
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
    if (_instance != null && _instance!.isOpen) {
      return _instance!;
    }

    final directory = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      schemas,
      directory: directory.path,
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
