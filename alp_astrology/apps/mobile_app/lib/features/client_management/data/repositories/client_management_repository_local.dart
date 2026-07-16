import '../../domain/client_management_repository.dart';
import '../../domain/entities/client.dart';
import '../datasources/client_local_datasource.dart';
import '../mappers/client_mapper.dart';

/// Local Isar-backed repository for client management.
class ClientManagementRepositoryLocal implements ClientManagementRepository {
  /// Creates [ClientManagementRepositoryLocal].
  const ClientManagementRepositoryLocal(this.localDataSource);

  /// Local datasource dependency.
  final ClientLocalDataSource localDataSource;

  @override
  Future<void> upsertClient(Client client) async {
    final existing = await localDataSource.getClientByClientId(client.id);
    if (existing != null) {
      ClientMapper.applyToCollection(existing, client);
      await localDataSource.saveClient(existing);
      return;
    }

    await localDataSource.saveClient(ClientMapper.toCollection(client));
  }

  @override
  Future<List<Client>> getClients() async {
    final records = await localDataSource.getClients();
    return records.map(ClientMapper.fromCollection).toList(growable: false);
  }

  @override
  Future<void> deleteClient(String clientId) {
    return localDataSource.deleteClient(clientId);
  }
}
