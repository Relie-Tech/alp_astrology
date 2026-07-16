/// Lightweight service locator abstraction for app-level registration.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  final Map<Type, Object> _services = <Type, Object>{};

  /// Registers a singleton instance by type.
  void register<T extends Object>(T service) {
    _services[T] = service;
  }

  /// Resolves a service by type.
  T resolve<T extends Object>() {
    final service = _services[T];
    if (service == null) {
      throw StateError('Service of type $T is not registered.');
    }
    return service as T;
  }
}

