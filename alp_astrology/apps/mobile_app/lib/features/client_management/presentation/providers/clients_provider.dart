import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';
import '../../domain/entities/client.dart';
import 'clients_state.dart';

/// Client list and search state backed by Isar persistence.
class ClientsNotifier extends Notifier<ClientsState> {
  int _loadGeneration = 0;
  int _nextClientId = 0;

  String _newClientId() {
    _nextClientId++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_nextClientId';
  }

  @override
  ClientsState build() {
    unawaited(loadClients());
    return const ClientsState();
  }

  void _invalidateInFlightLoads() {
    _loadGeneration++;
  }

  /// Loads all clients from local Isar storage.
  Future<void> loadClients() async {
    final generation = ++_loadGeneration;
    try {
      final repository = ref.read(clientRepositoryLocalProvider);
      final clients = await repository.getClients();
      if (generation != _loadGeneration) {
        return;
      }
      state = state.copyWith(clients: clients);
    } catch (e, stack) {
      debugPrint('[ClientsNotifier] loadClients warning: $e\n$stack');
    }
  }

  /// Updates the search query shown on the client list screen.
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Persists a client profile and updates in-memory state.
  Future<void> saveClient(Client client) async {
    _invalidateInFlightLoads();

    final repository = ref.read(clientRepositoryLocalProvider);
    await repository.upsertClient(client);

    final clients = List<Client>.from(state.clients);
    final existingIndex = clients.indexWhere((entry) => entry.id == client.id);
    if (existingIndex >= 0) {
      clients.removeAt(existingIndex);
    }
    clients.insert(0, client);

    state = state.copyWith(clients: clients);
  }

  /// Adds a new client and persists it locally.
  Future<void> addClient({
    required String name,
    required ClientGender gender,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    final client = Client(
      id: _newClientId(),
      name: trimmedName,
      gender: gender,
    );

    await saveClient(client);
  }

  /// Deletes a client locally and updates in-memory state.
  Future<void> deleteClient(String clientId) async {
    _invalidateInFlightLoads();

    final repository = ref.read(clientRepositoryLocalProvider);
    await repository.deleteClient(clientId);

    state = state.copyWith(
      clients: state.clients.where((client) => client.id != clientId).toList(),
    );
  }
}

/// Provider for client management state.
final clientsProvider =
    NotifierProvider<ClientsNotifier, ClientsState>(ClientsNotifier.new);

/// Convenience provider for filtered clients on the list screen.
final filteredClientsProvider = Provider<List<Client>>((ref) {
  return ref.watch(clientsProvider).filteredClients;
});

/// Eagerly loads persisted clients when the app starts.
final clientsStartupProvider = Provider<void>((ref) {
  ref.watch(clientsProvider);
});
