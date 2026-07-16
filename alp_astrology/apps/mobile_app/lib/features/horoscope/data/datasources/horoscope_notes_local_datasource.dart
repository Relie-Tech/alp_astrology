import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';

/// Local persistence for horoscope notes.
abstract class HoroscopeNotesLocalDataSource {
  Future<String?> loadNotes(String clientId);

  Future<void> saveNotes({
    required String clientId,
    required String notes,
  });
}

/// Isar-backed implementation of [HoroscopeNotesLocalDataSource].
class HoroscopeNotesLocalDataSourceImpl implements HoroscopeNotesLocalDataSource {
  const HoroscopeNotesLocalDataSourceImpl(this._database);

  final IsarDatabase _database;

  Future<Isar> _isar() => _database.open();

  @override
  Future<String?> loadNotes(String clientId) async {
    final isar = await _isar();
    final record = await isar.horoscopeNotesCollections
        .filter()
        .clientIdEqualTo(clientId)
        .findFirst();
    return record?.notes;
  }

  @override
  Future<void> saveNotes({
    required String clientId,
    required String notes,
  }) async {
    final trimmed = notes.trim();
    final isar = await _isar();
    await isar.writeTxn(() async {
      if (trimmed.isEmpty) {
        await isar.horoscopeNotesCollections
            .filter()
            .clientIdEqualTo(clientId)
            .deleteAll();
        return;
      }

      final existing = await isar.horoscopeNotesCollections
          .filter()
          .clientIdEqualTo(clientId)
          .findFirst();

      final record = existing ?? HoroscopeNotesCollection();
      record
        ..clientId = clientId
        ..notes = notes
        ..updatedAt = DateTime.now();

      await isar.horoscopeNotesCollections.put(record);
    });
  }
}
