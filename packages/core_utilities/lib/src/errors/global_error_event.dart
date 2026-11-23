import 'package:equatable/equatable.dart';

/// Event broadcasted across the app for cross-cutting global errors.
class GlobalErrorEvent extends Equatable {
  const GlobalErrorEvent({
    required this.code,
    this.message,
    this.metadata = const <String, Object?>{},
  });

  final String code;
  final String? message;
  final Map<String, Object?> metadata;

  @override
  List<Object?> get props => [code, message, metadata];
}
