# Changelog

## [0.4.0] - 2026-12-29
### Changed
- Bound `CorePersistenceModule.secureStorage` on iOS and macOS to `KeychainAccessibility.first_unlock_this_device` so device-local secrets are excluded from encrypted cloud/device backups.
- Normalized `flutter_secure_storage` v10+ Android reset sentinel (`"Data has been reset"`) to `null` inside `SecureCachingManagerImpl.readRaw`.
- Widened `flutter_secure_storage` dependency constraint to `>=9.2.4 <11.0.0` for v10 compatibility.

## [0.3.0] - 2026-12-15
### Changed
- Split source files to one public type per file and upgraded `get_it` to `^9.2.1`.

## [0.2.0] - 2026-11-23
### Changed
- Focused strictly on local key-value caching: moved `ApiRateLimiter` to `core_networking` and `BiometricSessionHolder` to `core_biometric`.
- Removed deprecated Android `encryptedSharedPreferences: true` option in favor of modern `FlutterSecureStorage` defaults.

## [0.1.0] - 2026-11-22
### Added
- Initial release.
