import 'package:alp_database/alp_database.dart';

/// Local datasource contract for client persistence.
abstract class ClientLocalDataSource {
  /// Creates or updates a client record.
  Future<void> saveClient(ClientCollection client);

  /// Returns all client records.
  Future<List<ClientCollection>> getClients();

  /// Returns a client by id.
  Future<ClientCollection?> getClientByClientId(String clientId);

  /// Deletes a client by id.
  Future<void> deleteClient(String clientId);
}

