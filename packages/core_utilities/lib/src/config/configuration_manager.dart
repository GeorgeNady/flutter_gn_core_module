import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Standard deployment environment tiers.
enum EnvironmentType {
  dev,
  staging,
  uat,
  production;

  bool get isProduction => this == EnvironmentType.production;

  bool get isDebugFriendly =>
      this == EnvironmentType.dev || this == EnvironmentType.staging;
}

/// Typed key for reading/writing runtime flags and values in [ConfigurationManager].
class ConfigurationKey extends Equatable {
  const ConfigurationKey(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Centralized runtime key-value configuration registry.
abstract interface class ConfigurationManager {
  T? get<T>(ConfigurationKey key);

  T getOrDefault<T>(ConfigurationKey key, T defaultValue);

  void set<T>(ConfigurationKey key, T value);

  void setAll(Map<ConfigurationKey, Object?> values);

  bool contains(ConfigurationKey key);

  void remove(ConfigurationKey key);

  void clear();
}

@LazySingleton(as: ConfigurationManager)
class ConfigurationManagerImpl implements ConfigurationManager {
  ConfigurationManagerImpl();

  final Map<String, Object?> _store = <String, Object?>{};

  @override
  T? get<T>(ConfigurationKey key) {
    final value = _store[key.name];
    return value is T ? value : null;
  }

  @override
  T getOrDefault<T>(ConfigurationKey key, T defaultValue) =>
      get<T>(key) ?? defaultValue;

  @override
  void set<T>(ConfigurationKey key, T value) {
    _store[key.name] = value;
  }

  @override
  void setAll(Map<ConfigurationKey, Object?> values) {
    for (final entry in values.entries) {
      _store[entry.key.name] = entry.value;
    }
  }

  @override
  bool contains(ConfigurationKey key) => _store.containsKey(key.name);

  @override
  void remove(ConfigurationKey key) => _store.remove(key.name);

  @override
  void clear() => _store.clear();
}
