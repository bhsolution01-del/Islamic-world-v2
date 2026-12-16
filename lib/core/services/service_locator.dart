/// Minimal, dependency-free service locator.
///
/// Islamic World avoids heavyweight state-management packages in its foundation.
/// This tiny registry is enough to wire the few long-lived services the app
/// needs (storage today, local repositories in later phases) while keeping all
/// construction and lookup in one place.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  final Map<Type, Object> _services = <Type, Object>{};

  /// Registers (or replaces) a service instance.
  void register<T extends Object>(T service) {
    _services[T] = service;
  }

  /// Resolves a registered service.
  T get<T extends Object>() {
    final Object? service = _services[T];
    if (service == null) {
      throw StateError(
        'Service of type $T has not been registered. '
        'Register it during AppBootstrap.initialize().',
      );
    }
    return service as T;
  }

  /// Whether a service of the given type is available.
  bool isRegistered<T extends Object>() => _services.containsKey(T);
}
