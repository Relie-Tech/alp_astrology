import 'package:isar/isar.dart';

import 'collections/collections.dart';

/// Isar database contract wrapper for app-level access.
abstract class IsarDatabase {
  /// Opens and returns an Isar instance.
  Future<Isar> open();

  /// Provides all configured collection schemas.
  List<CollectionSchema> get schemas => <CollectionSchema>[
        ClientCollectionSchema,
        HoroscopeCollectionSchema,
        ReportCollectionSchema,
        LicenseCollectionSchema,
        LocationCollectionSchema,
      ];
}
