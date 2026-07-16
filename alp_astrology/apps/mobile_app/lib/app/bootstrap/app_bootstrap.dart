import '../../core/services/default_services.dart';
import '../../core/services/service_registration.dart';

/// Application bootstrap for dependency registration.
abstract final class AppBootstrap {
  /// Registers default dependencies for architecture scaffold.
  static void configureDependencies() {
    ServiceRegistration.registerAll(
      localStorageService: const NoopLocalStorageService(),
      secureStorageService: const NoopSecureStorageService(),
      connectivityService: const NoopConnectivityService(),
      loggingService: const NoopLoggingService(),
    );

    // Astrology engine mode defaults to mock via `engineTypeProvider`.
    // Switch to real when alp_engine pipeline is fully wired.
  }
}

