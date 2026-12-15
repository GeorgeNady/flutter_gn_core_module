# core_data

Pure-Dart data-layer abstractions bridging `core_networking` (`RestResult` / `NetworkError`) and `core_domain` (`CoreResult` / `CoreFailure`).

## Key Components

- `BaseRepository`: Orchestrates remote calls (`executeRemote`), local reads (`executeLocal`), offline-first streams (`executeOfflineFirst`), and safe arbitrary operations (`executeSafe`).
- `NetworkErrorToFailureMapper` / `DefaultNetworkErrorToFailureMapper`: Translates HTTP-standard `NetworkError` subtypes into domain `CoreFailure` instances. Extend or replace to map backend-specific `BusinessNetworkError` codes into custom `CoreFailure` subclasses.
