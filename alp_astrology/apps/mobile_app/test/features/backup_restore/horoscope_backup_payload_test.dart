import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/backup_restore/domain/horoscope_backup_payload.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';

void main() {
  test('HoroscopeBackupPayload round-trips clients', () {
    final original = HoroscopeBackupPayload(
      version: HoroscopeBackupPayload.currentVersion,
      createdAt: DateTime.utc(2026, 7, 13, 10),
      clients: const [
        Client(
          id: 'c1',
          name: 'Arun',
          gender: ClientGender.male,
          dateOfBirth: null,
          timeOfBirth: null,
          country: 'India',
          state: 'TN',
          city: 'Chennai',
          latitude: 13.08,
          longitude: 80.27,
          timezone: 'Asia/Kolkata',
        ),
      ],
      preferences: const {'ayanamsa': 'lahiri'},
    );

    final restored = HoroscopeBackupPayload.fromJson(original.toJson());
    expect(restored.version, 1);
    expect(restored.clients, hasLength(1));
    expect(restored.clients.first.id, 'c1');
    expect(restored.clients.first.name, 'Arun');
    expect(restored.clients.first.city, 'Chennai');
    expect(restored.clients.first.latitude, 13.08);
    expect(restored.preferences['ayanamsa'], 'lahiri');
  });
}
