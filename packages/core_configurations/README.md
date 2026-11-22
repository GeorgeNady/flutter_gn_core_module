# `core_configurations`

Domain-agnostic runtime configuration, environment management, device metadata, SSL pinning config, and HMAC request signing.

## Key Components

| Component | Purpose |
| --- | --- |
| `EnvironmentType` | `dev`, `staging`, `uat`, `production` |
| `ConfigurationManager` / `ConfigurationKey` | Typed extensible runtime key-value configuration registry |
| `NetworkConfig` / `UrlsProvider` / `JwtConfig` | Environment HTTP, URL, and JWT configuration models |
| `SessionHeaderProvider` | Generic contract for injecting session-scoped headers |
| `DeviceInfoProvider` | Cross-platform device & app metadata (`device_info_plus` + `package_info_plus`) |
| `CertificateProvider` / `SslConfiguration` | SSL/TLS certificate & SHA-256 SPKI pin configuration |
| `SignatureProvider` | Constant-time HMAC-SHA256 request signing & verification |

## DI Registration

Include `ExternalModule(CoreConfigurationsPackageModule)` in your app's `@InjectableInit`.
