import 'base_mapper.dart';

extension BaseMapperListX<I, O> on BaseMapper<I, O> {
  List<O> mapList(Iterable<I> inputs) => inputs.map(map).toList();
}
