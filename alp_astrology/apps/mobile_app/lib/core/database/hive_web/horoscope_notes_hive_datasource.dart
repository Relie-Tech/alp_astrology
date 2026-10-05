import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/horoscope/data/datasources/horoscope_notes_local_datasource.dart';

class HoroscopeNotesHiveDataSourceImpl implements HoroscopeNotesLocalDataSource {
  static const String _boxName = 'horoscope_notes_web_box';
  Box<String>? _box;

  Future<Box<String>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<String>(_boxName);
    return _box!;
  }

  @override
  Future<String?> loadNotes(String clientId) async {
    final box = await _getBox();
    return box.get(clientId);
  }

  @override
  Future<void> saveNotes({
    required String clientId,
    required String notes,
  }) async {
    final box = await _getBox();
    await box.put(clientId, notes);
  }
}
