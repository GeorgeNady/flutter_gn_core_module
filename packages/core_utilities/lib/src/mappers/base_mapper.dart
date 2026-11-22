/// Unidirectional mapper transforming [I] into [O].
abstract interface class BaseMapper<I, O> {
  O map(I input);
}

/// Extension adding list-mapping convenience to any [BaseMapper].
extension BaseMapperListX<I, O> on BaseMapper<I, O> {
  List<O> mapList(Iterable<I> inputs) => inputs.map(map).toList();
}
