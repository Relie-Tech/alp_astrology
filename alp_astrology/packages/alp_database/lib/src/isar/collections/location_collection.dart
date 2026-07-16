import 'package:isar/isar.dart';

part 'location_collection.g.dart';

/// Offline global birth-place record (country → state → city).
@collection
class LocationCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// Stable external id: `country|state|city` (lowercase).
  @Index(unique: true)
  late String locationId;

  /// Country display name.
  @Index(caseSensitive: false)
  late String country;

  /// State / province display name.
  @Index(caseSensitive: false)
  late String state;

  /// City / town display name.
  @Index(caseSensitive: false)
  late String city;

  /// Lowercase city for prefix search.
  @Index(caseSensitive: false)
  late String citySearch;

  /// Decimal latitude.
  late double latitude;

  /// Decimal longitude.
  late double longitude;

  /// IANA timezone id.
  late String timezone;
}
