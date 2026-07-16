import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';

import 'client_local_datasource.dart';

/// Isar-backed implementation of [ClientLocalDataSource].
class ClientLocalDataSourceImpl implements ClientLocalDataSource {
  /// Creates [ClientLocalDataSourceImpl].
  const ClientLocalDataSourceImpl(this._database);

  final IsarDatabase _database;

  Future<Isar> _isar() => _database.open();

  @override
  Future<void> saveClient(ClientCollection client) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      final existing = await isar.clientCollections
          .filter()
          .clientIdEqualTo(client.clientId)
          .findFirst();

      if (existing != null) {
        client.id = existing.id;
        client.createdAt = existing.createdAt;
      }

      client.updatedAt = DateTime.now();
      await isar.clientCollections.put(client);
    });
  }

  @override
  Future<List<ClientCollection>> getClients() async {
    final isar = await _isar();
    return isar.clientCollections.where().sortByUpdatedAtDesc().findAll();
  }

  @override
  Future<ClientCollection?> getClientByClientId(String clientId) async {
    final isar = await _isar();
    return isar.clientCollections
        .filter()
        .clientIdEqualTo(clientId)
        .findFirst();
  }

  @override
  Future<void> deleteClient(String clientId) async {
    final isar = await _isar();
    await isar.writeTxn(() async {
      await isar.clientCollections
          .filter()
          .clientIdEqualTo(clientId)
          .deleteAll();
    });
  }
}
