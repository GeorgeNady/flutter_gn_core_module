import 'package:equatable/equatable.dart';

/// Generic selectable wrapper for list/dropdown items.
class SelectedItem<T> extends Equatable {
  const SelectedItem({
    required this.item,
    this.isSelected = false,
  });

  final T item;
  final bool isSelected;

  SelectedItem<T> copyWith({T? item, bool? isSelected}) => SelectedItem<T>(
        item: item ?? this.item,
        isSelected: isSelected ?? this.isSelected,
      );

  @override
  List<Object?> get props => [item, isSelected];
}

/// Pairs an operation result with its measured execution [duration].
class TimedResult<T> extends Equatable {
  const TimedResult({
    required this.value,
    required this.duration,
  });

  final T value;
  final Duration duration;

  @override
  List<Object?> get props => [value, duration];
}
