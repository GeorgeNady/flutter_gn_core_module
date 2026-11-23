/// Unidirectional mapper transforming [I] into [O].
abstract interface class BaseMapper<I, O> {
  O map(I input);
}

extension BaseMapperListX<I, O> on BaseMapper<I, O> {
  List<O> mapList(Iterable<I> inputs) => inputs.map(map).toList();
}

/// Bidirectional mapper between a data-layer model [D] and a domain model [M].
abstract interface class DomainMapper<D, M> implements BaseMapper<D, M> {
  M toDomain(D data);

  D fromDomain(M domain);

  @override
  M map(D input) => toDomain(input);
}
