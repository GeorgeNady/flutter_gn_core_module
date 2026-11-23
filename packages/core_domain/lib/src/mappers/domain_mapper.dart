import 'base_mapper.dart';

/// Bidirectional mapper between a data-layer model [D] and a domain model [M].
abstract interface class DomainMapper<D, M> implements BaseMapper<D, M> {
  M toDomain(D data);

  D fromDomain(M domain);

  @override
  M map(D input) => toDomain(input);
}
