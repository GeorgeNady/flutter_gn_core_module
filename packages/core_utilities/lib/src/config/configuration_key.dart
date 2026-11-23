import 'package:equatable/equatable.dart';

/// Typed key for reading/writing runtime flags and values in `ConfigurationManager`.
class ConfigurationKey extends Equatable {
  const ConfigurationKey(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
