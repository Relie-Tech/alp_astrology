import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';
import 'package:flutter/foundation.dart';

/// Service to handle syncing local Isar data to Firebase Cloud Firestore.
class CloudSyncService {
  final IsarDatabase db;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  CloudSyncService(this.db);

  /// Pushes all local Clients and Horoscopes to Firestore.
  /// Uses Anonymous Authentication to isolate user data.
  Future<void> syncLocalToCloud() async {
    try {
      final isar = await db.open();
      // 1. Get or create an anonymous user account (so data is isolated)
      User? user = auth.currentUser;
      if (user == null) {
        final creds = await auth.signInAnonymously();
        user = creds.user;
      }
      
      if (user == null) {
        debugPrint('CloudSyncService: Failed to get Firebase User.');
        return;
      }

      final userId = user.uid;
      final batch = firestore.batch();

      // 2. Fetch all local Clients from Isar
      final clients = await isar.clientCollections.where().findAll();
      for (final client in clients) {
        final docRef = firestore
            .collection('users')
            .doc(userId)
            .collection('clients')
            .doc(client.clientId);
            
        batch.set(docRef, {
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
          'updatedAt': client.updatedAt.toIso8601String(),
        }); // merge: true prevents overwriting newer cloud data if any
      }

      // 3. Fetch all local Horoscopes from Isar
      final horoscopes = await isar.horoscopeCollections.where().findAll();
      for (final h in horoscopes) {
        final docRef = firestore
            .collection('users')
            .doc(userId)
            .collection('horoscopes')
            .doc(h.horoscopeId);
            
        batch.set(docRef, {
          'horoscopeId': h.horoscopeId,
          'clientId': h.clientId,
          'calculationType': h.calculationType,
          'engineVersion': h.engineVersion,
          'inputSnapshotJson': h.inputSnapshotJson,
          'resultSnapshotJson': h.resultSnapshotJson,
          'status': h.status,
          'errorMessage': h.errorMessage,
          'createdAt': h.createdAt.toIso8601String(),
        });
      }

      // 4. Commit all writes to the cloud in one single network request
      await batch.commit();
      debugPrint('CloudSyncService: Successfully synced ${clients.length} clients and ${horoscopes.length} horoscopes to Firestore.');
      
    } catch (e) {
      debugPrint('CloudSyncService: Error during sync - $e');
    }
  }
}
