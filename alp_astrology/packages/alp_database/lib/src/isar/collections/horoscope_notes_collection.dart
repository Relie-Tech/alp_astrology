import 'package:isar/isar.dart';

part 'horoscope_notes_collection.g.dart';

/// Horoscope-related free-form notes keyed by client.
@collection
class HoroscopeNotesCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// Related client identifier.
  @Index(unique: true, replace: true)
  late String clientId;

  /// User-entered horoscope notes.
  late String notes;

  /// Last update timestamp.
  late DateTime updatedAt;
}
