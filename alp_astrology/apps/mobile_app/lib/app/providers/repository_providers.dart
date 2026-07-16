import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/backup_restore/data/backup_restore_repository_impl.dart';
import '../../features/backup_restore/domain/backup_restore_repository.dart';
import '../../features/client_management/domain/client_management_repository.dart';
import '../../features/dashboard/domain/dashboard_repository.dart';
import '../../features/horoscope/domain/horoscope_repository.dart';
import '../../features/licensing/domain/licensing_repository.dart';
import '../../features/reports/domain/reports_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import 'isar_providers.dart';
import 'service_providers.dart';

/// Dashboard repository provider pattern.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  ref.watch(localStorageServiceProvider);
  throw UnimplementedError('Bind DashboardRepository implementation in DI.');
});

/// Client management repository provider.
final clientManagementRepositoryProvider = Provider<ClientManagementRepository>(
  (ref) => ref.watch(clientRepositoryLocalProvider),
);

/// Horoscope repository provider pattern.
final horoscopeRepositoryProvider = Provider<HoroscopeRepository>((ref) {
  ref.watch(localStorageServiceProvider);
  throw UnimplementedError('Bind HoroscopeRepository implementation in DI.');
});

/// Reports repository provider pattern.
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  ref.watch(localStorageServiceProvider);
  throw UnimplementedError('Bind ReportsRepository implementation in DI.');
});

/// Licensing repository provider pattern.
final licensingRepositoryProvider = Provider<LicensingRepository>((ref) {
  ref.watch(secureStorageServiceProvider);
  throw UnimplementedError('Bind LicensingRepository implementation in DI.');
});

/// Google Drive backup / restore (paid) repository.
final backupRestoreRepositoryProvider = Provider<BackupRestoreRepository>((ref) {
  return BackupRestoreRepositoryImpl(
    clientRepository: ref.watch(clientRepositoryLocalProvider),
  );
});

/// Settings repository provider pattern.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  ref.watch(localStorageServiceProvider);
  throw UnimplementedError('Bind SettingsRepository implementation in DI.');
});

