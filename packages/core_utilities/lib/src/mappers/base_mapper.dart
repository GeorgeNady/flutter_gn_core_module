/// Unidirectional cross-layer mapper transforming [I] into [O].
abstract interface class BaseMapper<I, O> {
  O map(I input);
}
