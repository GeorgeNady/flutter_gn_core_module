# `core_device`

Single-responsibility Flutter hardware & OS bindings package. Isolates native platform plugins so `core_utilities` and `core_networking` remain 100% Pure Dart.

## Key Components
- `DeviceInfo` & `DeviceInfoProvider` — Cross-platform device & app metadata (`device_info_plus` + `package_info_plus`)
- `ConnectivityMonitorImpl` — Flutter `connectivity_plus` implementation of `core_networking`'s `ConnectivityMonitor`

## DI Registration
Include `ExternalModule(CoreDevicePackageModule)` in your app's `@InjectableInit`.
