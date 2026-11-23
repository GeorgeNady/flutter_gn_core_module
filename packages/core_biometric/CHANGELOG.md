# Changelog

## [0.2.0] - 2026-11-23
### Changed
- Removed internal dependencies on `core_crypto` and `core_utilities` (now 0 internal deps).
- Moved `BiometricSessionHolder` from `core_persistence` into `core_biometric`.
- Added `BiometricProvider.canAuthenticate()`.
- Removed software-AES `BiometricCryptoProvider` (not hardware-bound in Flutter).

## [0.1.0] - 2026-11-22
### Added
- Initial release.
