import '../../domain/entities/client.dart';

/// State for the client list feature.
class ClientsState {
  /// Creates [ClientsState].
  const ClientsState({
    this.clients = const [],
    this.searchQuery = '',
  });

  /// All clients loaded from local storage.
  final List<Client> clients;

  /// Current search text.
  final String searchQuery;

  /// Clients matching [searchQuery] (case-insensitive name filter).
  List<Client> get filteredClients {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return clients;
    }
    return clients
        .where((client) => client.name.toLowerCase().contains(query))
        .toList();
  }

  /// Creates a copy with optional overrides.
  ClientsState copyWith({
    List<Client>? clients,
    String? searchQuery,
  }) {
    return ClientsState(
      clients: clients ?? this.clients,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
