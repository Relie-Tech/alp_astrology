import 'entities/client.dart';

/// Domain repository abstraction for client management feature.
abstract class ClientManagementRepository {
  /// Creates or updates a client profile record.
  Future<void> upsertClient(Client client);

  /// Returns all client profiles.
  Future<List<Client>> getClients();

  /// Deletes a client profile.
  Future<void> deleteClient(String clientId);
}
