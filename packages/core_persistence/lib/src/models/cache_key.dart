import 'package:equatable/equatable.dart';

/// Extensible, domain-agnostic cache key.
///
/// Storage security level is chosen explicitly by injecting the desired
/// [CachingManager] backend (e.g. `@Named(CachingQualifiers.secure)` vs
/// `@Named(CachingQualifiers.standard)`).
class CacheKey extends Equatable {
  const CacheKey(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
