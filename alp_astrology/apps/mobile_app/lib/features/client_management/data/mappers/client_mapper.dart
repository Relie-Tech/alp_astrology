import 'package:alp_database/alp_database.dart';

import '../../domain/entities/client.dart';

/// Maps between domain [Client] and [ClientCollection].
class ClientMapper {
  const ClientMapper._();

  static const String _genderPrefix = '__gender__:';
  static const String _countryPrefix = '__country__:';
  static const String _statePrefix = '__state__:';
  static const String _cityPrefix = '__city__:';

  /// Maps a domain client to a new [ClientCollection] record.
  static ClientCollection toCollection(Client client, {DateTime? now}) {
    final timestamp = now ?? DateTime.now();
    final collection = ClientCollection()
      ..createdAt = timestamp;
    applyToCollection(collection, client, now: timestamp);
    return collection;
  }

  /// Applies [client] values onto an existing [ClientCollection].
  static void applyToCollection(
    ClientCollection collection,
    Client client, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    collection
      ..clientId = client.id
      ..fullName = client.name
      ..dateOfBirth = _formatDate(client.dateOfBirth)
      ..birthTime = _formatTime(client.timeOfBirth)
      ..birthPlace = _formatBirthPlace(client)
      ..latitude = client.latitude ?? 0
      ..longitude = client.longitude ?? 0
      ..timezone = client.timezone
      ..notes = _encodeNotes(client)
      ..updatedAt = timestamp;
  }

  /// Maps a persisted [ClientCollection] to a domain [Client].
  static Client fromCollection(ClientCollection collection) {
    final notes = _parseNotes(collection.notes);
    return Client(
      id: collection.clientId,
      name: collection.fullName,
      gender: notes.gender,
      dateOfBirth: _parseDate(collection.dateOfBirth),
      timeOfBirth: _parseTime(collection.birthTime),
      country: notes.country,
      state: notes.state,
      city: notes.city,
      latitude: _parseCoordinate(collection.latitude),
      longitude: _parseCoordinate(collection.longitude),
      timezone: collection.timezone,
    );
  }

  static String _encodeNotes(Client client) {
    final lines = <String>[
      '$_genderPrefix${client.gender.name}',
      if (client.country.trim().isNotEmpty)
        '$_countryPrefix${client.country.trim()}',
      if (client.state.trim().isNotEmpty) '$_statePrefix${client.state.trim()}',
      if (client.city.trim().isNotEmpty) '$_cityPrefix${client.city.trim()}',
    ];
    return lines.join('\n');
  }

  static ({
    ClientGender gender,
    String country,
    String state,
    String city,
  }) _parseNotes(String? notes) {
    var gender = ClientGender.other;
    var country = '';
    var state = '';
    var city = '';

    final value = notes ?? '';
    if (value.isEmpty) {
      return (gender: gender, country: country, state: state, city: city);
    }

    if (!value.contains('\n') && value.startsWith(_genderPrefix)) {
      gender = _parseGender(value.substring(_genderPrefix.length));
      return (gender: gender, country: country, state: state, city: city);
    }

    for (final rawLine in value.split('\n')) {
      final line = rawLine.trim();
      if (line.startsWith(_genderPrefix)) {
        gender = _parseGender(line.substring(_genderPrefix.length));
      } else if (line.startsWith(_countryPrefix)) {
        country = line.substring(_countryPrefix.length);
      } else if (line.startsWith(_statePrefix)) {
        state = line.substring(_statePrefix.length);
      } else if (line.startsWith(_cityPrefix)) {
        city = line.substring(_cityPrefix.length);
      }
    }

    return (gender: gender, country: country, state: state, city: city);
  }

  static ClientGender _parseGender(String genderName) {
    return ClientGender.values.firstWhere(
      (gender) => gender.name == genderName,
      orElse: () => ClientGender.other,
    );
  }

  static String _formatBirthPlace(Client client) {
    final parts = <String>[
      client.city.trim(),
      client.state.trim(),
      client.country.trim(),
    ].where((part) => part.isNotEmpty);
    return parts.join(', ');
  }

  static String _formatDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String _formatTime(DateTime? time) {
    if (time == null) {
      return '';
    }
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static DateTime? _parseDate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final parts = trimmed.split('-');
    if (parts.length != 3) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime(year, month, day);
  }

  static DateTime? _parseTime(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final parts = trimmed.split(':');
    if (parts.length < 2) {
      return null;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    return DateTime(2000, 1, 1, hour, minute);
  }

  static double? _parseCoordinate(double value) {
    if (value == 0) {
      return null;
    }
    return value;
  }
}
