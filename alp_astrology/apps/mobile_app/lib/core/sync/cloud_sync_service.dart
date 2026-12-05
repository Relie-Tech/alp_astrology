import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:alp_database/alp_database.dart';
import 'package:isar/isar.dart';
import 'package:flutter/foundation.dart';

import '../../features/client_management/data/datasources/client_local_datasource.dart';

/// Service to handle bi-directional synchronization between local database
/// (Isar on Mobile, Hive on Web) and Firebase Cloud Firestore.
class CloudSyncService {
  final IsarDatabase? db;
  final ClientLocalDataSource? clientDataSource;
  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  FirebaseFirestore get firestore => _firestore ?? FirebaseFirestore.instance;
  FirebaseAuth get auth => _auth ?? FirebaseAuth.instance;

  CloudSyncService(
    this.db, {
    this.clientDataSource,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore,
        _auth = auth;

  /// Factory constructor for modern provider-based injection.
  factory CloudSyncService.withDataSource({
    required ClientLocalDataSource clientDataSource,
    IsarDatabase? db,
  }) {
    return CloudSyncService(db, clientDataSource: clientDataSource);
  }

  bool get _isFirebaseReady => _auth != null || Firebase.apps.isNotEmpty;

  /// Current Firebase user, if signed in.
  User? get currentUser {
    if (!_isFirebaseReady) return null;
    try {
      return auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Whether user is signed in with a real account (Google or Email), not anonymous.
  bool get isAuthenticated {
    final user = currentUser;
    return user != null && !user.isAnonymous;
  }

  /// User display identifier (Email, Display Name, or Anonymous ID).
  String get userIdentifier {
    final user = currentUser;
    if (user == null) return 'Not signed in';
    if (user.displayName != null && user.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    if (user.email != null && user.email!.isNotEmpty) {
      return user.email!;
    }
    return 'Guest User (${user.uid.substring(0, 6)}...)';
  }

  /// Sign in using Google Account.
  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      final userCred = await auth.signInWithPopup(googleProvider);
      debugPrint('CloudSyncService: Google Sign-in (Web Popup) successful for ${userCred.user?.email}');
      return userCred;
    }
    final googleSignIn = GoogleSignIn();
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw StateError('Google Sign-In was cancelled.');
    }
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCred = await auth.signInWithCredential(credential);
    debugPrint('CloudSyncService: Google Sign-in successful for ${userCred.user?.email}');
    return userCred;
  }

  /// Sign in using Email and Password.
  Future<UserCredential> signInWithEmail(String email, String password) async {
    final userCred = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    debugPrint('CloudSyncService: Email Sign-in successful for ${userCred.user?.email}');
    return userCred;
  }

  /// Register new user using Email and Password.
  Future<UserCredential> signUpWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    final creds = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName != null && displayName.trim().isNotEmpty) {
      await creds.user?.updateDisplayName(displayName.trim());
    }
    debugPrint('CloudSyncService: Email Sign-up successful for ${creds.user?.email}');
    return creds;
  }

  /// Sign out current user.
  Future<void> signOut() async {
    await auth.signOut();
    debugPrint('CloudSyncService: User signed out.');
  }

  /// Ensures user is signed into Firebase (reusing existing user or anonymous fallback).
  Future<User?> _ensureUser() async {
    User? user = auth.currentUser;
    if (user == null) {
      try {
        final creds = await auth.signInAnonymously();
        user = creds.user;
      } catch (e) {
        debugPrint('CloudSyncService: Anonymous sign-in failed: $e');
      }
    }
    return user;
  }

  /// Pushes local clients (and horoscopes if on mobile) up to Firestore.
  Future<int> syncLocalToCloud() async {
    try {
      final user = await _ensureUser();
      if (user == null) {
        debugPrint('CloudSyncService: Failed to get Firebase User.');
        throw StateError(
          'Cloud Account-ல் Sign In செய்யப்படவில்லை. மேலே உள்ள Profile ஐகானை அழுத்தி Sign In செய்யவும்.',
        );
      }

      final userId = user.uid;
      final batch = firestore.batch();
      var clientCount = 0;

      // 1. Fetch clients via ClientLocalDataSource if available, else fallback to Isar
      List<ClientCollection> clients = [];
      if (clientDataSource != null) {
        clients = await clientDataSource!.getClients();
      } else if (db != null && !kIsWeb) {
        final isar = await db!.open();
        clients = await isar.clientCollections.where().findAll();
      }

      for (final client in clients) {
        final docRef = firestore
            .collection('users')
            .doc(userId)
            .collection('clients')
            .doc(client.clientId);

        batch.set(
          docRef,
          {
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
          },
          SetOptions(merge: true),
        );
        clientCount++;
      }

      // 2. Fetch horoscopes on Mobile Isar if available
      if (db != null && !kIsWeb) {
        try {
          final isar = await db!.open();
          final horoscopes = await isar.horoscopeCollections.where().findAll();
          for (final h in horoscopes) {
            final docRef = firestore
                .collection('users')
                .doc(userId)
                .collection('horoscopes')
                .doc(h.horoscopeId);

            batch.set(
              docRef,
              {
                'horoscopeId': h.horoscopeId,
                'clientId': h.clientId,
                'calculationType': h.calculationType,
                'engineVersion': h.engineVersion,
                'inputSnapshotJson': h.inputSnapshotJson,
                'resultSnapshotJson': h.resultSnapshotJson,
                'status': h.status,
                'errorMessage': h.errorMessage,
                'createdAt': h.createdAt.toIso8601String(),
              },
              SetOptions(merge: true),
            );
          }
        } catch (e) {
          debugPrint('CloudSyncService: Warning reading local horoscopes - $e');
        }
      }

      await batch.commit();
      debugPrint('CloudSyncService: Successfully uploaded $clientCount clients to Firestore.');
      return clientCount;
    } catch (e) {
      debugPrint('CloudSyncService: Error during syncLocalToCloud - $e');
      rethrow;
    }
  }

  /// Pulls clients from Firestore and saves them into the local datasource.
  Future<int> syncCloudToLocal() async {
    try {
      final user = await _ensureUser();
      if (user == null) {
        debugPrint('CloudSyncService: Failed to get Firebase User.');
        throw StateError(
          'Cloud Account-ல் Sign In செய்யப்படவில்லை. மேலே உள்ள Profile ஐகானை அழுத்தி Sign In செய்யவும்.',
        );
      }

      final userId = user.uid;
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('clients')
          .get();

      var downloadedCount = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final client = ClientCollection()
          ..clientId = data['clientId'] as String? ?? doc.id
          ..fullName = data['fullName'] as String? ?? ''
          ..dateOfBirth = data['dateOfBirth'] as String? ?? ''
          ..birthTime = data['birthTime'] as String? ?? ''
          ..birthPlace = data['birthPlace'] as String? ?? ''
          ..latitude = (data['latitude'] as num?)?.toDouble() ?? 0.0
          ..longitude = (data['longitude'] as num?)?.toDouble() ?? 0.0
          ..timezone = data['timezone'] as String? ?? 'Asia/Kolkata'
          ..phoneNumber = data['phoneNumber'] as String?
          ..email = data['email'] as String?
          ..notes = data['notes'] as String?
          ..createdAt = DateTime.tryParse(data['createdAt'] as String? ?? '') ?? DateTime.now()
          ..updatedAt = DateTime.tryParse(data['updatedAt'] as String? ?? '') ?? DateTime.now();

        if (clientDataSource != null) {
          await clientDataSource!.saveClient(client);
          downloadedCount++;
        } else if (db != null && !kIsWeb) {
          final isar = await db!.open();
          await isar.writeTxn(() async {
            final existing = await isar.clientCollections
                .filter()
                .clientIdEqualTo(client.clientId)
                .findFirst();
            if (existing != null) {
              client.id = existing.id;
            }
            await isar.clientCollections.put(client);
          });
          downloadedCount++;
        }
      }

      debugPrint('CloudSyncService: Successfully pulled $downloadedCount clients from Firestore.');
      return downloadedCount;
    } catch (e) {
      debugPrint('CloudSyncService: Error during syncCloudToLocal - $e');
      rethrow;
    }
  }

  /// Full bi-directional sync: downloads newer cloud records first, then pushes local records.
  Future<({int uploaded, int downloaded})> syncBidirectional() async {
    final downloaded = await syncCloudToLocal();
    final uploaded = await syncLocalToCloud();
    return (uploaded: uploaded, downloaded: downloaded);
  }
}
