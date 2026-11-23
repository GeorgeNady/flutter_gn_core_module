# `core_domain` (Pure Dart)

Single-responsibility **Pure Dart** Clean Architecture domain layer package. Contains pure abstract foundations and immutable domain models (no DI boilerplate required).

## Key Components

| Component | Responsibility |
| --- | --- |
| `BaseRepository` | Lean remote/local orchestration (`execute`, `executeWithRetry`, `executeWithErrorResult`, `executeOfflineFirst`) |
| `CoreResult<T>` & `CoreFailure<T>` | Unified domain sealed result hierarchy + `ErrorMapper` / `ResultErrorMapper` |
| `CoreUseCase` family | `CoreUseCase`, `CoreFlowUseCase`, `CoreResultUseCase`, `CoreResultErrorUseCase`, `CoreOfflineFirstFlowUseCase`, `NoParams` |
| `BaseMapper<I, O>` & `DomainMapper<D, M>` | Model mapping contracts |
| `PageRequest`, `PaginatedResult<Key, T>`, `PagingState<Key, T>` | Immutable Flutter/BLoC-friendly pagination models |
| `SyncState<T>` | Async resource synchronization state |

## Usage Examples

### 1. Implementing a Repository (`BaseRepository`)
```dart
import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';

class ProductRepositoryImpl extends BaseRepository implements ProductRepository {
  ProductRepositoryImpl(this._remote, this._local, this._mapper);

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;
  final DomainMapper<ProductDto, Product> _mapper;

  @override
  Future<RestResult<Product>> getProduct(String id) => execute<Product, ProductDto>(
        fetchFromRemote: () => _remote.getProduct(id),
        mapRemoteToDomain: (dto) => dto == null ? null : _mapper.toDomain(dto),
        saveDomainData: (product) async {
          if (product != null) await _local.save(product);
        },
      );

  @override
  Stream<RestResult<List<Product>>> watchCatalog() =>
      executeOfflineFirst<List<Product>, List<ProductDto>>(
        fetchFromLocal: _local.getAll,
        fetchFromRemote: _remote.getAll,
        mapRemoteToDomain: (dtos) => dtos == null ? null : _mapper.mapList(dtos),
        saveDomainData: (items) async {
          if (items != null) await _local.saveAll(items);
        },
        showDataOnFailure: true, // Keep showing cached items when offline
      );
}
```

### 2. Implementing Use Cases (`CoreResultUseCase` & `CoreOfflineFirstFlowUseCase`)
```dart
class ProductErrorMapper implements ErrorMapper {
  @override
  CoreFailure<T> mapError<T>(RestResultFailure<dynamic> failure) {
    return CoreBusinessFailure<T>(
      code: failure.errorBody?.errorCode,
      message: failure.localizedErrorMessage ?? failure.errorReason,
    );
  }
}

class GetProductUseCase extends CoreResultUseCase<String, Product> {
  GetProductUseCase(this._repo, ProductErrorMapper errorMapper)
      : super(errorMapper: errorMapper);

  final ProductRepository _repo;

  @override
  Future<CoreResult<Product>> execute(String productId) async {
    return switch (await _repo.getProduct(productId)) {
      final RestResultSuccess<Product> success => handleSuccess(success),
      final RestResultFailure<Product> failure => handleFailure(failure),
    };
  }
}

class WatchCatalogUseCase
    extends CoreOfflineFirstFlowUseCase<NoParams, List<Product>> {
  WatchCatalogUseCase(this._repo);

  final ProductRepository _repo;

  @override
  Stream<CoreResult<List<Product>>> execute(NoParams input) {
    return _repo.watchCatalog().map(
          (result) => switch (result) {
            final RestResultSuccess<List<Product>> s => handleSuccess(s),
            final RestResultFailure<List<Product>> f => handleFailure(f),
          },
        );
  }
}
```

### 3. Consuming `CoreResult` & `PagingState`
```dart
final result = await getProductUseCase('prod-1');
result.fold(
  onSuccess: (product) => emit(LoadedState(product!)),
  onFailure: (failure) => switch (failure) {
    CoreNoInternetFailure() => emitSideEffect(const ShowOfflineBanner()),
    CoreUnauthorizedFailure() => emitSideEffect(const NavigateToLogin()),
    CoreBusinessFailure(:final message) => emit(ErrorState(message ?? 'Error')),
    _ => emit(ErrorState(failure.message ?? 'Unexpected error')),
  },
);

// Appending a paginated page inside a BLoC state
final updatedPaging = state.paging.appendPage(
  PaginatedResult<int, Product>(items: nextItems, nextKey: nextPage),
);
```
