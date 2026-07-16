import 'package:alp_database/alp_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/features/client_management/data/datasources/client_local_datasource.dart';
import 'package:alp_mobile_app/features/client_management/data/mappers/client_mapper.dart';
import 'package:alp_mobile_app/features/client_management/data/repositories/client_management_repository_local.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';

class _InMemoryClientLocalDataSource implements ClientLocalDataSource {
  final Map<String, ClientCollection> _clients = <String, ClientCollection>{};

  @override
  Future<void> saveClient(ClientCollection client) async {
    _clients[client.clientId] = client;
  }

  @override
  Future<List<ClientCollection>> getClients() async {
    final clients = _clients.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return clients;
  }

  @override
  Future<ClientCollection?> getClientByClientId(String clientId) async {
    return _clients[clientId];
  }

  @override
  Future<void> deleteClient(String clientId) async {
    _clients.remove(clientId);
  }
}

void main() {
  late ClientManagementRepositoryLocal repository;

  setUp(() {
    repository = ClientManagementRepositoryLocal(_InMemoryClientLocalDataSource());
  });

  test('persists, reloads, and deletes clients', () async {
    const client = Client(
      id: 'client-1',
      name: 'Priya',
      gender: ClientGender.female,
    );

    await repository.upsertClient(client);

    final loaded = await repository.getClients();
    expect(loaded, hasLength(1));
    expect(loaded.first.name, 'Priya');
    expect(loaded.first.gender, ClientGender.female);

    await repository.deleteClient('client-1');
    expect(await repository.getClients(), isEmpty);
  });

  test('updates existing client by clientId', () async {
    await repository.upsertClient(
      const Client(id: 'client-2', name: 'Kri', gender: ClientGender.other),
    );
    await repository.upsertClient(
      const Client(
        id: 'client-2',
        name: 'Kri Updated',
        gender: ClientGender.female,
      ),
    );

    final loaded = await repository.getClients();
    expect(loaded, hasLength(1));
    expect(loaded.first.name, 'Kri Updated');
    expect(loaded.first.gender, ClientGender.female);
  });

  test('persists full client profile and reloads birth details', () async {
    final client = Client(
      id: 'client-4',
      name: 'Meera',
      gender: ClientGender.female,
      dateOfBirth: DateTime(1988, 7, 20),
      timeOfBirth: DateTime(2000, 1, 1, 6, 15),
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    await repository.upsertClient(client);
    final loaded = await repository.getClients();

    expect(loaded.single.hasCompleteBirthProfile, isTrue);
    expect(loaded.single.city, 'Chennai');
    expect(loaded.single.dateOfBirth, client.dateOfBirth);
    expect(loaded.single.timeOfBirth?.hour, 6);
  });
}
