import 'package:isar/isar.dart';

part 'horoscope_collection.g.dart';

/// Local Isar collection for horoscope calculation snapshots.
@collection
class HoroscopeCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// External horoscope calculation identifier.
  late String horoscopeId;

  /// Related client identifier.
  late String clientId;

  /// Calculation type (horoscope/alp/arp/dasha).
  late String calculationType;

  /// Engine version.
  late String engineVersion;

  /// Serialized request payload.
  late String inputSnapshotJson;

  /// Serialized result payload.
  late String resultSnapshotJson;

  /// Status label.
  late String status;

  /// Optional error details.
  String? errorMessage;

  /// Record creation timestamp.
  late DateTime createdAt;
}
