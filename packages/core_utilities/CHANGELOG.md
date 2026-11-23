# Changelog

## [0.2.0] - 2026-11-23
### Changed
- Converted to a **100% Pure Dart** package (removed Flutter SDK and `connectivity_plus` dependency).
- Absorbed `EnvironmentType` and `ConfigurationManager` / `ConfigurationKey`.
- Moved networking models to `core_networking`, domain classes to `core_domain`, `UiMode` to `core_presentation`, and `ConnectivityMonitorImpl` to `core_device`.
- Removed redundant stdlib wrappers (`JsonMappingProvider`, `CountDownTimerProvider`, `SelectedItem`, `TimedResult`, `PushNotificationManager`).

## [0.1.0] - 2026-11-22
### Added
- Initial release.
