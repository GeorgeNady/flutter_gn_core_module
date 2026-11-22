# Changelog

All notable changes to the `flutter_core` workspace will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-11-22

### Added
- Initial Dart 3.11+ Pub Workspace + Melos 7.x multi-module monorepo setup.
- `core_utilities`: `BaseRepository`, `RestResult`, `RestErrorResult`, `Result`, mappers, pagination, `ConnectivityMonitor`, `GlobalErrorBus`, `PushNotificationManager`, `LocaleManager`, providers, and extensions.
- `core_screen_name_provider`: `ScreenNameProvider` and `RouteScreenNameObserver`.
- `core_configurations`: `EnvironmentType`, `ConfigurationManager`, `NetworkConfig`, `DeviceInfoProvider`, `SslConfiguration`, `SignatureProvider`, `JwtConfig`, `UrlsProvider`.
- `core_crypto`: `CryptoManager`, AES-GCM/CBC, RSA-OAEP, SHA-256/512, HMAC, ECDH X25519, JWS HS256, `KeystoreManager`, `EncryptedTimestampGenerator`.
- `core_biometric`: `BiometricProvider` and `BiometricCryptoProvider` with typed exceptions.
- `core_persistence`: `CachingManager` (secure, standard, in-memory) with TTL, `ApiRateLimiter`, `BiometricSessionHolder`.
- `core_networking`: `DioFactory`, `SafeApiCaller`, pluggable parsers, interceptors (auth, refresh, headers, connectivity, caching, invalidation, empty stripping, logger).
- `core_presentation`: `BaseBloc`, `StatelessBlocWidget`, `StatefulBlocWidget`, `BlocSideEffectListener`, `CoreUseCase` family, `CoreResult`, `ActiveSessionManager`, `DeepLinkManager`, and platform contracts.
- `core_test_utilities`: `FixtureFactory`, `RandomData`, `TestStreamObserver`, `BlocSideEffectCollector`, `collectPages`, and fakes.
