# `core_device`

Single-responsibility Flutter hardware & OS bindings package. Isolates native platform plugins so `core_utilities` and `core_networking` remain 100% Pure Dart.

## Key Components

| Component | Responsibility |
| --- | --- |
| `DeviceInfo` & `DeviceInfoProvider` | Cross-platform device & app metadata (`device_info_plus` + `package_info_plus`) |
| `ConnectivityMonitorImpl` | Flutter `connectivity_plus` binding for `core_networking`'s `ConnectivityMonitor` |

## DI Registration

Include `ExternalModule(CoreDevicePackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Reading Device & App Metadata (`DeviceInfoProvider`)
```dart
import 'package:core_device/core_device.dart';

Future<Map<String, String>> buildDeviceHeaders(
  DeviceInfoProvider deviceInfoProvider,
) async {
  final info = await deviceInfoProvider.getDeviceInfo();
  return {
    'X-Platform': info.platform, // android, ios, web, macos, windows, linux
    'X-Device-Model': info.model,
    'X-OS-Version': info.osVersion,
    'X-App-Version': '${info.appVersion}+${info.buildNumber}',
    if (info.deviceId != null) 'X-Device-Id': info.deviceId!,
  };
}
```

### 2. Observing Connectivity Changes (`ConnectivityMonitor`)
```dart
import 'package:core_networking/core_networking.dart';

// Automatically resolved to core_device's ConnectivityMonitorImpl via DI
final connectivity = sl<ConnectivityMonitor>();

final isOnline = await connectivity.isConnected;

final subscription = connectivity.onStatusChanged.listen((status) {
  if (!status.isConnected) {
    // Show offline banner
  }
});
```
