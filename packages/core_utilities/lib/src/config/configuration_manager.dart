import 'configuration_key.dart';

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
