import 'package:equatable/equatable.dart';

/// Extensible, domain-agnostic cache key.
class CacheKey extends Equatable {
  const CacheKey(
    this.name, {
    this.encrypted = false,
  });

  final String name;
  final bool encrypted;

  @override
  List<Object?> get props => [name, encrypted];
}
