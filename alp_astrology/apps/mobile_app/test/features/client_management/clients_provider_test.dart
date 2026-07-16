import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alp_mobile_app/app/providers/isar_providers.dart';
import 'package:alp_mobile_app/features/client_management/domain/client_management_repository.dart';
import 'package:alp_mobile_app/features/client_management/domain/entities/client.dart';
import 'package:alp_mobile_app/features/client_management/presentation/providers/clients_provider.dart';
import 'package:alp_mobile_app/features/horoscope/presentation/providers/birth_details_provider.dart';

class _FakeClientRepository implements ClientManagementRepository {
  final List<Client> _clients = <Client>[];

  @override
  Future<void> upsertClient(Client client) async {
    _clients.removeWhere((entry) => entry.id == client.id);
    _clients.insert(0, client);
  }

  @override
  Future<List<Client>> getClients() async {
    return List<Client>.unmodifiable(_clients);
  }

  @override
  Future<void> deleteClient(String clientId) async {
    _clients.removeWhere((entry) => entry.id == clientId);
  }
}

void main() {
  test('loads clients on startup and supports save, search, delete', () async {
    final repository = _FakeClientRepository();
    final container = ProviderContainer(
      overrides: [
        clientRepositoryLocalProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    await container.read(clientsProvider.notifier).loadClients();
    expect(container.read(clientsProvider).clients, isEmpty);

    await container.read(clientsProvider.notifier).addClient(
          name: 'Ravi',
          gender: ClientGender.male,
        );
    await container.read(clientsProvider.notifier).addClient(
          name: 'Priya',
          gender: ClientGender.female,
        );

    expect(container.read(clientsProvider).clients, hasLength(2));

    container.read(clientsProvider.notifier).setSearchQuery('pri');
    expect(container.read(filteredClientsProvider), hasLength(1));
    expect(container.read(filteredClientsProvider).first.name, 'Priya');

    final clientId = container.read(clientsProvider).clients.first.id;
    await container.read(clientsProvider.notifier).deleteClient(clientId);
    expect(container.read(clientsProvider).clients, hasLength(1));
  });

  test('birth details loads persisted client profile', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    const client = Client(
      id: '1',
      name: 'Ravi',
      gender: ClientGender.male,
      country: 'India',
      state: 'Tamil Nadu',
      city: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      timezone: 'Asia/Kolkata',
    );

    final enriched = client.copyWith(
      dateOfBirth: DateTime(1990, 5, 15),
      timeOfBirth: DateTime(2000, 1, 1, 10, 30),
    );

    container.read(birthDetailsProvider.notifier).loadForClient(enriched);
    final form = container.read(birthDetailsProvider);

    expect(form.country, 'India');
    expect(form.city, 'Chennai');
    expect(form.dateOfBirth, enriched.dateOfBirth);
    expect(form.timeOfBirth?.hour, 10);
    expect(form.latitude, '13.0827');
  });
}
