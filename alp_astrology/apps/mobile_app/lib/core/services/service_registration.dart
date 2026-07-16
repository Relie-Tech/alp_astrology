import '../di/service_locator.dart';
import 'app_services.dart';

/// Registers application-wide service abstractions and implementations.
abstract final class ServiceRegistration {
  /// Registers all services in a central location.
  static void registerAll({
    required LocalStorageService localStorageService,
    required SecureStorageService secureStorageService,
    required ConnectivityService connectivityService,
    required LoggingService loggingService,
  }) {
    final locator = ServiceLocator.instance;
    locator.register<LocalStorageService>(localStorageService);
    locator.register<SecureStorageService>(secureStorageService);
    locator.register<ConnectivityService>(connectivityService);
    locator.register<LoggingService>(loggingService);
  }
}

