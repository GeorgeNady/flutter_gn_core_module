# `core_domain` (Pure Dart)

Single-responsibility **Pure Dart** Clean Architecture domain layer package.

## Key Components
- `BaseRepository` — Lean remote/local orchestration (`execute`, `executeWithRetry`, `executeWithErrorResult`, `executeOfflineFirst`)
- `CoreResult<T>` & `CoreFailure<T>` — Unified domain sealed result hierarchy + `ErrorMapper` / `ResultErrorMapper`
- `CoreUseCase` family — `CoreUseCase`, `CoreFlowUseCase`, `CoreResultUseCase`, `CoreResultErrorUseCase`, `CoreOfflineFirstFlowUseCase`, `NoParams`
- `BaseMapper<I, O>` & `DomainMapper<D, M>` — Model mapping contracts
- `PageRequest`, `PaginatedResult<Key, T>`, `PagingState<Key, T>` — Immutable Flutter/BLoC-friendly pagination models
- `SyncState<T>` — Async resource synchronization state

## Usage
`core_domain` contains pure abstract foundations and immutable domain models — no DI microPackage boilerplate required.
