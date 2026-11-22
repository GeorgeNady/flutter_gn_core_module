# `core_utilities`

Domain-agnostic foundation package shared across all `flutter_core` modules.

## Key Components

| Component | Purpose |
| --- | --- |
| `BaseRepository` | Standardized `execute`, `executeCoreResponse`, `executeWithRetry`, `executeWithErrorResult`, and offline-first `Stream` helpers |
| `RestResult<T>` / `RestErrorResult<T, E>` | Sealed API result wrappers with `fold` and `map` |
| `Result<T>` | Sealed `Success<T>` / `Failure<T>` wrapper for non-network operations |
| `BaseMapper<I, O>` / `DomainMapper<D, M>` | Unidirectional and bidirectional model mappers |
| `CorePagingSource<Key, Value>` | Key/cursor-based pagination abstraction + `PagingState` |
| `ConnectivityMonitor` | Normalized connectivity status stream backed by `connectivity_plus` |
| `GlobalErrorBus` | Segregated `GlobalErrorSender` / `GlobalErrorReceiver` broadcast event bus |
| `PushNotificationManager` | Pure vendor-agnostic push notification interface (no Firebase lock-in) |
| `LocaleManager` | Active language & RTL state management |
| Providers | `TimeUtilsProvider`, `RandomizationProvider`, `JsonMappingProvider`, `NumberFormattingProvider`, `CountDownTimerProvider` |
| `EmptyJsonValueStripper` | Recursive JSON empty-string / null cleaner |
| Extensions | `CoreStringX`, `CoreNumX`, `CoreIterableX`, `CoreListX`, `CoreDateTimeX`, `CoreDurationX`, `CoreUint8ListX`, `CoreEnumLookupX` |

## DI Registration

Include `ExternalModule(CoreUtilitiesPackageModule)` in your app's `@InjectableInit`.

## Usage Example

```dart
class UserRepository extends BaseRepository {
  Stream<RestResult<User>> observeUser() => executeOfflineFirstFlow<User, UserDto>(
        fetchFromLocal: () => localDao.getUser(),
        fetchFromRemote: () => remoteApi.getUser(),
        mapRemoteToDomain: (dto) => dto == null ? null : mapper.toDomain(dto),
        saveDomainData: (user) => localDao.saveUser(user),
      );
}
```
