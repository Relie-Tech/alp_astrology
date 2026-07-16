import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/data/mappers/client_mapper.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';

void main() {
  group('ClientMapper', () {
    test('maps domain client to collection and back', () {
      const client = Client(
        id: 'client-1',
        name: 'Ravi',
        gender: ClientGender.male,
      );

      final collection = ClientMapper.toCollection(
        client,
        now: DateTime(2024, 1, 1),
      );

      expect(collection.clientId, 'client-1');
      expect(collection.fullName, 'Ravi');
      expect(collection.notes, '__gender__:male');

      final mapped = ClientMapper.fromCollection(collection);
      expect(mapped.id, 'client-1');
      expect(mapped.name, 'Ravi');
      expect(mapped.gender, ClientGender.male);
    });

    test('maps full client profile fields', () {
      final client = Client(
        id: 'client-2',
        name: 'Priya',
        gender: ClientGender.female,
        dateOfBirth: DateTime(1992, 3, 10),
        timeOfBirth: DateTime(2000, 1, 1, 8, 45),
        country: 'India',
        state: 'Kerala',
        city: 'Kochi',
        latitude: 9.9312,
        longitude: 76.2673,
        timezone: 'Asia/Kolkata',
      );

      final collection = ClientMapper.toCollection(client);
      final mapped = ClientMapper.fromCollection(collection);

      expect(collection.dateOfBirth, '1992-03-10');
      expect(collection.birthTime, '08:45');
      expect(collection.birthPlace, 'Kochi, Kerala, India');
      expect(collection.latitude, closeTo(9.9312, 0.0001));
      expect(collection.longitude, closeTo(76.2673, 0.0001));
      expect(collection.timezone, 'Asia/Kolkata');
      expect(collection.notes, contains('__country__:India'));
      expect(mapped.id, client.id);
      expect(mapped.name, client.name);
      expect(mapped.gender, client.gender);
      expect(mapped.dateOfBirth, client.dateOfBirth);
      expect(mapped.timeOfBirth, client.timeOfBirth);
      expect(mapped.country, client.country);
      expect(mapped.state, client.state);
      expect(mapped.city, client.city);
      expect(mapped.latitude, client.latitude);
      expect(mapped.longitude, client.longitude);
      expect(mapped.timezone, client.timezone);
    });
  });
}
