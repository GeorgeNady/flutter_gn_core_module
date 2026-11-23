import 'package:equatable/equatable.dart';

/// Base class for all immutable BLoC UI states.
abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => [];
}
