import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../core/services/app_services.dart';

/// Exposes [ServiceLocator] through Riverpod.
final serviceLocatorProvider = Provider<ServiceLocator>(
  (ref) => ServiceLocator.instance,
);

/// Local storage service provider.
final localStorageServiceProvider = Provider<LocalStorageService>(
  (ref) => ref.read(serviceLocatorProvider).resolve<LocalStorageService>(),
);

/// Secure storage service provider.
final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => ref.read(serviceLocatorProvider).resolve<SecureStorageService>(),
);

/// Connectivity service provider.
final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ref.read(serviceLocatorProvider).resolve<ConnectivityService>(),
);

/// Logging service provider.
final loggingServiceProvider = Provider<LoggingService>(
  (ref) => ref.read(serviceLocatorProvider).resolve<LoggingService>(),
);

