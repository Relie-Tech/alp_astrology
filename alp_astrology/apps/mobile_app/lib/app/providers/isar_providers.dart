import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:alp_database/alp_database.dart';
import '../../core/database/isar/isar_database_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/client_management/data/datasources/client_local_datasource.dart';
import '../../features/client_management/data/datasources/client_local_datasource_impl.dart';
import '../../core/database/hive_web/client_hive_datasource.dart';
import '../../core/database/hive_web/location_hive_datasource.dart';
import '../../features/client_management/data/repositories/client_management_repository_local.dart';
import '../../features/location/data/datasources/location_local_datasource.dart';
import '../../features/location/data/datasources/location_local_datasource_impl.dart';
import '../../features/location/data/repositories/location_repository_local.dart';
import '../../features/location/data/services/location_index_cache.dart';
import '../../features/location/domain/location_repository.dart';
import '../../features/horoscope/data/datasources/horoscope_local_datasource.dart';
import '../../features/horoscope/data/repositories/horoscope_repository_local.dart';
import '../../features/licensing/data/datasources/license_local_datasource.dart';
import '../../features/licensing/data/repositories/licensing_repository_local.dart';
import '../../features/reports/data/datasources/report_local_datasource.dart';
import '../../features/reports/data/repositories/reports_repository_local.dart';
import '../../features/client_management/domain/client_management_repository.dart';
import '../../features/horoscope/domain/horoscope_repository.dart';
import '../../features/licensing/domain/licensing_repository.dart';
import '../../features/reports/domain/reports_repository.dart';

/// Isar database provider.
final isarDatabaseProvider = Provider<IsarDatabase>((ref) {
  throw UnimplementedError(
    'IsarDatabase must be overridden at app startup.',
  );
});

final clientLocalDataSourceProvider = Provider<ClientLocalDataSource>((ref) {
  if (kIsWeb) return ClientHiveDataSourceImpl();
  return ClientLocalDataSourceImpl(ref.watch(isarDatabaseProvider));
});

/// Horoscope local datasource provider placeholder.
final horoscopeLocalDataSourceProvider =
    Provider<HoroscopeLocalDataSource>((ref) {
  ref.watch(isarDatabaseProvider);
  throw UnimplementedError('Bind HoroscopeLocalDataSource implementation.');
});

/// Report local datasource provider placeholder.
final reportLocalDataSourceProvider = Provider<ReportLocalDataSource>((ref) {
  ref.watch(isarDatabaseProvider);
  throw UnimplementedError('Bind ReportLocalDataSource implementation.');
});

/// License local datasource provider placeholder.
final licenseLocalDataSourceProvider = Provider<LicenseLocalDataSource>((ref) {
  ref.watch(isarDatabaseProvider);
  throw UnimplementedError('Bind LicenseLocalDataSource implementation.');
});

/// Client repository provider using local datasource pattern.
final clientRepositoryLocalProvider = Provider<ClientManagementRepository>(
  (ref) => ClientManagementRepositoryLocal(ref.watch(clientLocalDataSourceProvider)),
);

/// Location index cache singleton.
final locationIndexCacheProvider = Provider<LocationIndexCache>(
  (ref) => LocationIndexCache(),
);

final locationLocalDataSourceProvider = Provider<LocationLocalDataSource>(
  (ref) {
    if (kIsWeb) return LocationHiveDataSourceImpl();
    return LocationLocalDataSourceImpl(ref.watch(isarDatabaseProvider));
  }
);

/// Location repository provider.
final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepositoryLocal(
    dataSource: ref.watch(locationLocalDataSourceProvider),
    indexCache: ref.watch(locationIndexCacheProvider),
  ),
);

/// Horoscope repository provider using local datasource pattern.
final horoscopeRepositoryLocalProvider = Provider<HoroscopeRepository>(
  (ref) => HoroscopeRepositoryLocal(ref.watch(horoscopeLocalDataSourceProvider)),
);

/// Reports repository provider using local datasource pattern.
final reportsRepositoryLocalProvider = Provider<ReportsRepository>(
  (ref) => ReportsRepositoryLocal(ref.watch(reportLocalDataSourceProvider)),
);

/// Licensing repository provider using local datasource pattern.
final licensingRepositoryLocalProvider = Provider<LicensingRepository>(
  (ref) => LicensingRepositoryLocal(ref.watch(licenseLocalDataSourceProvider)),
);

/// Opens Isar and returns provider overrides for [ProviderScope].
Future<List<Override>> createIsarProviderOverrides() async {
  if (kIsWeb) {
    await Hive.initFlutter();
  }
  
  final database = IsarDatabaseImpl();
  if (!kIsWeb) {
    try {
      await database.open();
    } catch (e, stack) {
      debugPrint('[IsarInit] Warning opening DB: $e\n$stack');
    }
  }
  return <Override>[
    isarDatabaseProvider.overrideWithValue(database),
  ];
}
