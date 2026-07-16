import '../../client_management/domain/entities/client.dart';

/// Versioned JSON payload for Google Drive client backup.
class HoroscopeBackupPayload {
  const HoroscopeBackupPayload({
    required this.version,
    required this.createdAt,
    required this.clients,
    this.preferences = const <String, String>{},
  });

  static const int currentVersion = 1;
  static const String appId = 'alp_astrology';

  final int version;
  final DateTime createdAt;
  final List<Client> clients;
  final Map<String, String> preferences;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'version': version,
      'app': appId,
      'createdAt': createdAt.toIso8601String(),
      'clients': clients.map(ClientBackupCodec.toJson).toList(growable: false),
      'preferences': preferences,
    };
  }

  static HoroscopeBackupPayload fromJson(Map<String, dynamic> json) {
    final rawClients = json['clients'];
    if (rawClients is! List) {
      throw const FormatException('Backup file has no clients list.');
    }
    final clients = <Client>[];
    for (final entry in rawClients) {
      if (entry is Map<String, dynamic>) {
        clients.add(ClientBackupCodec.fromJson(entry));
      } else if (entry is Map) {
        clients.add(
          ClientBackupCodec.fromJson(Map<String, dynamic>.from(entry)),
        );
      }
    }

    final rawPrefs = json['preferences'];
    final preferences = <String, String>{};
    if (rawPrefs is Map) {
      rawPrefs.forEach((key, value) {
        if (key != null && value != null) {
          preferences['$key'] = '$value';
        }
      });
    }

    final createdRaw = json['createdAt']?.toString();
    return HoroscopeBackupPayload(
      version: (json['version'] as num?)?.toInt() ?? 1,
      createdAt: createdRaw == null
          ? DateTime.now()
          : DateTime.tryParse(createdRaw) ?? DateTime.now(),
      clients: clients,
      preferences: preferences,
    );
  }
}

/// JSON codec for [Client] rows inside a backup file.
abstract final class ClientBackupCodec {
  static Map<String, dynamic> toJson(Client client) {
    return <String, dynamic>{
      'id': client.id,
      'name': client.name,
      'gender': client.gender.name,
      'dateOfBirth': client.dateOfBirth?.toIso8601String(),
      'timeOfBirth': client.timeOfBirth?.toIso8601String(),
      'country': client.country,
      'state': client.state,
      'city': client.city,
      'latitude': client.latitude,
      'longitude': client.longitude,
      'timezone': client.timezone,
    };
  }

  static Client fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString().trim();
    final name = (json['name'] ?? '').toString().trim();
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('Backup client is missing id or name.');
    }

    return Client(
      id: id,
      name: name,
      gender: _genderFrom((json['gender'] ?? 'other').toString()),
      dateOfBirth: _parseDate(json['dateOfBirth']),
      timeOfBirth: _parseDate(json['timeOfBirth']),
      country: (json['country'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      timezone: (json['timezone'] ?? '').toString(),
    );
  }

  static ClientGender _genderFrom(String raw) {
    switch (raw.toLowerCase()) {
      case 'male':
        return ClientGender.male;
      case 'female':
        return ClientGender.female;
      default:
        return ClientGender.other;
    }
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw == null) {
      return null;
    }
    return DateTime.tryParse(raw.toString());
  }

  static double? _parseDouble(Object? raw) {
    if (raw == null) {
      return null;
    }
    if (raw is num) {
      return raw.toDouble();
    }
    return double.tryParse(raw.toString());
  }
}
