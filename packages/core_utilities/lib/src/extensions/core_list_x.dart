extension CoreListX<T> on List<T> {
  List<List<T>> chunked(int size) {
    assert(size > 0, 'chunk size must be positive');
    final chunks = <List<T>>[];
    for (var i = 0; i < length; i += size) {
      final end = (i + size < length) ? i + size : length;
      chunks.add(sublist(i, end));
    }
    return chunks;
  }
}
