# Changelog

## [0.4.0] - 2026-12-19
### Changed
- Vendored `flutter_gn_mvi_bloc_widget` v1.1.0 (dba7c47) into `core_presentation`; dropped the git dependency.

## [0.2.0] - 2026-11-23
### Changed
- Moved all `CoreUseCase` classes and `CoreResult` into the new `core_domain` module.
- Absorbed `ScreenNameProvider` + `RouteScreenNameObserver` and `UiMode`.
- Added Flutter-idiomatic `SessionTimeoutScope` widget hooking `AppLifecycleListener` and pointer events into `ActiveSessionManager`.
- Removed empty unimplemented platform contract shells (`CoreNavigator`, `ResultNavigator`, `PermissionManager`, `FileManager`, `ShareSheetManager`).

## [0.1.0] - 2026-11-22
### Added
- Initial release.
