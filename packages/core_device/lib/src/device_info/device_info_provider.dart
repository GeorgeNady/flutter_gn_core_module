import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Platform-agnostic snapshot of device & application metadata.
class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.platform,
    required this.model,
    required this.osVersion,
    required this.appVersion,
    required this.buildNumber,
    required this.packageName,
    this.deviceId,
    this.isPhysicalDevice = true,
  });

  final String platform;
  final String model;
  final String osVersion;
  final String appVersion;
  final String buildNumber;
  final String packageName;
  final String? deviceId;
  final bool isPhysicalDevice;

  @override
  List<Object?> get props => [
        platform,
        model,
        osVersion,
        appVersion,
        buildNumber,
        packageName,
        deviceId,
        isPhysicalDevice,
      ];
}

abstract interface class DeviceInfoProvider {
  Future<DeviceInfo> getDeviceInfo();
}

@LazySingleton(as: DeviceInfoProvider)
class DeviceInfoProviderImpl implements DeviceInfoProvider {
  DeviceInfoProviderImpl(this._deviceInfoPlugin);

  final DeviceInfoPlugin _deviceInfoPlugin;
  DeviceInfo? _cached;

  @override
  Future<DeviceInfo> getDeviceInfo() async {
    if (_cached != null) return _cached!;

    final packageInfo = await PackageInfo.fromPlatform();
    var platform = defaultTargetPlatform.name;
    var model = 'unknown';
    var osVersion = 'unknown';
    String? deviceId;
    var isPhysical = true;

    if (kIsWeb) {
      final web = await _deviceInfoPlugin.webBrowserInfo;
      platform = 'web';
      model = web.browserName.name;
      osVersion = web.appVersion ?? 'unknown';
      deviceId = web.userAgent;
    } else {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final android = await _deviceInfoPlugin.androidInfo;
          platform = 'android';
          model = '${android.manufacturer} ${android.model}'.trim();
          osVersion = android.version.release;
          deviceId = android.id;
          isPhysical = android.isPhysicalDevice;
        case TargetPlatform.iOS:
          final ios = await _deviceInfoPlugin.iosInfo;
          platform = 'ios';
          model = ios.utsname.machine;
          osVersion = ios.systemVersion;
          deviceId = ios.identifierForVendor;
          isPhysical = ios.isPhysicalDevice;
        case TargetPlatform.macOS:
          final mac = await _deviceInfoPlugin.macOsInfo;
          platform = 'macos';
          model = mac.model;
          osVersion = mac.osRelease;
          deviceId = mac.systemGUID;
        case TargetPlatform.windows:
          final win = await _deviceInfoPlugin.windowsInfo;
          platform = 'windows';
          model = win.productName;
          osVersion =
              '${win.majorVersion}.${win.minorVersion}.${win.buildNumber}';
          deviceId = win.deviceId;
        case TargetPlatform.linux:
          final linux = await _deviceInfoPlugin.linuxInfo;
          platform = 'linux';
          model = linux.prettyName;
          osVersion = linux.versionId ?? 'unknown';
          deviceId = linux.machineId;
        case TargetPlatform.fuchsia:
          platform = 'fuchsia';
      }
    }

    _cached = DeviceInfo(
      platform: platform,
      model: model,
      osVersion: osVersion,
      appVersion: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
      packageName: packageInfo.packageName,
      deviceId: deviceId,
      isPhysicalDevice: isPhysical,
    );
    return _cached!;
  }
}
