import 'package:equatable/equatable.dart';

/// Flutter/BLoC-friendly pagination request (supports page-number or cursor APIs).
class PageRequest<Key> extends Equatable {
  const PageRequest({
    this.key,
    this.pageSize = 20,
  }) : assert(pageSize > 0, 'pageSize must be positive');

  final Key? key;
  final int pageSize;

  @override
  List<Object?> get props => [key, pageSize];
}
