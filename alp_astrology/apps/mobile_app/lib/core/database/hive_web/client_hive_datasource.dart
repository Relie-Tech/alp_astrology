import 'dart:convert';
import 'package:alp_database/alp_database.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/client_management/data/datasources/client_local_datasource.dart';

class ClientHiveDataSourceImpl implements ClientLocalDataSource {
  static const String _boxName = 'clients_web_box';
  Box<String>? _box;

  Future<Box<String>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<String>(_boxName);
    return _box!;
  }

  @override
  Future<void> saveClient(ClientCollection client) async {
    final box = await _getBox();
    if (client.clientId.isEmpty) {
      client.clientId = DateTime.now().millisecondsSinceEpoch.toString();
    }
    
    final map = {
      'clientId': client.clientId,
      'fullName': client.fullName,
      'dateOfBirth': client.dateOfBirth,
      'birthTime': client.birthTime,
      'birthPlace': client.birthPlace,
      'latitude': client.latitude,
      'longitude': client.longitude,
      'timezone': client.timezone,
      'phoneNumber': client.phoneNumber,
      'email': client.email,
      'notes': client.notes,
      'createdAt': client.createdAt.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    
    await box.put(client.clientId, jsonEncode(map));
  }

  @override
  Future<List<ClientCollection>> getClients() async {
    final box = await _getBox();
    final List<ClientCollection> clients = [];
    for (final key in box.keys) {
      final jsonStr = box.get(key);
      if (jsonStr != null) {
        clients.add(_fromJson(jsonStr));
      }
    }
    clients.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return clients;
  }

  @override
  Future<ClientCollection?> getClientByClientId(String clientId) async {
    final box = await _getBox();
    final jsonStr = box.get(clientId);
    if (jsonStr == null) return null;
    return _fromJson(jsonStr);
  }

  @override
  Future<void> deleteClient(String clientId) async {
    final box = await _getBox();
    await box.delete(clientId);
  }
  
  ClientCollection _fromJson(String jsonStr) {
    final map = jsonDecode(jsonStr);
    final c = ClientCollection();
    c.clientId = map['clientId'] ?? '';
    c.fullName = map['fullName'] ?? '';
    c.dateOfBirth = map['dateOfBirth'] ?? '';
    c.birthTime = map['birthTime'] ?? '';
    c.birthPlace = map['birthPlace'] ?? '';
    c.latitude = map['latitude'] ?? 0.0;
    c.longitude = map['longitude'] ?? 0.0;
    c.timezone = map['timezone'] ?? '';
    c.phoneNumber = map['phoneNumber'];
    c.email = map['email'];
    c.notes = map['notes'];
    c.createdAt = DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now();
    c.updatedAt = DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now();
    return c;
  }
}
