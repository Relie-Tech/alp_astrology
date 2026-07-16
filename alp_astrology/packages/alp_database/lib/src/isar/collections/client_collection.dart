import 'package:isar/isar.dart';

part 'client_collection.g.dart';

/// Local Isar collection for client records.
@collection
class ClientCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// External client identifier.
  late String clientId;

  /// Full name.
  late String fullName;

  /// Date of birth in ISO date format.
  late String dateOfBirth;

  /// Birth time in ISO/local time format.
  late String birthTime;

  /// Birth place.
  late String birthPlace;

  /// Birth latitude.
  late double latitude;

  /// Birth longitude.
  late double longitude;

  /// IANA timezone.
  late String timezone;

  /// Optional phone number.
  String? phoneNumber;

  /// Optional email address.
  String? email;

  /// Optional notes.
  String? notes;

  /// Creation timestamp.
  late DateTime createdAt;

  /// Last update timestamp.
  late DateTime updatedAt;
}
