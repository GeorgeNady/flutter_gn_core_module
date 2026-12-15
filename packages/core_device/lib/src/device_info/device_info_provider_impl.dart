import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'device_info.dart';
import 'device_info_provider.dart';
import 'device_platform.dart';

@LazySingleton(as: DeviceInfoProvider)
class DeviceInfoProviderImpl implements DeviceInfoProvider {
  DeviceInfoProviderImpl(
    this._deviceInfoPlugin, {
    Future<PackageInfo> Function()? packageInfoLoader,
  }) : _packageInfoLoader = packageInfoLoader ?? PackageInfo.fromPlatform;

  @factoryMethod
  factory DeviceInfoProviderImpl.di(DeviceInfoPlugin deviceInfoPlugin) =>
      DeviceInfoProviderImpl(deviceInfoPlugin);

  final DeviceInfoPlugin _deviceInfoPlugin;
  final Future<PackageInfo> Function() _packageInfoLoader;

  Future<DeviceInfo>? _inFlight;

  @override
  Future<DeviceInfo> getDeviceInfo() {
    final existing = _inFlight;
    if (existing != null) return existing;

    final future = _loadDeviceInfo().catchError((Object error, StackTrace st) {
      _inFlight = null;
      Error.throwWithStackTrace(error, st);
    });
    _inFlight = future;
    return future;
  }

  Future<DeviceInfo> _loadDeviceInfo() async {
    final packageInfo = await _packageInfoLoader();
    var platform = DevicePlatform.unknown;
    var model = 'unknown';
    var osVersion = 'unknown';
    var isPhysical = true;

    if (kIsWeb) {
      final web = await _deviceInfoPlugin.webBrowserInfo;
      platform = DevicePlatform.web;
      model = web.browserName.name;
      osVersion = web.appVersion ?? 'unknown';
    } else {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final android = await _deviceInfoPlugin.androidInfo;
          platform = DevicePlatform.android;
          model = '${android.manufacturer} ${android.model}'.trim();
          osVersion = android.version.release;
          isPhysical = android.isPhysicalDevice;
        case TargetPlatform.iOS:
          final ios = await _deviceInfoPlugin.iosInfo;
          platform = DevicePlatform.ios;
          model = ios.utsname.machine;
          osVersion = ios.systemVersion;
          isPhysical = ios.isPhysicalDevice;
        case TargetPlatform.macOS:
          final mac = await _deviceInfoPlugin.macOsInfo;
          platform = DevicePlatform.macos;
          model = mac.model;
          osVersion = mac.osRelease;
        case TargetPlatform.windows:
          final win = await _deviceInfoPlugin.windowsInfo;
          platform = DevicePlatform.windows;
          model = win.productName;
          osVersion =
              '${win.majorVersion}.${win.minorVersion}.${win.buildNumber}';
        case TargetPlatform.linux:
          final linux = await _deviceInfoPlugin.linuxInfo;
          platform = DevicePlatform.linux;
          model = linux.prettyName;
          osVersion = linux.versionId ?? 'unknown';
        case TargetPlatform.fuchsia:
          platform = DevicePlatform.fuchsia;
      }
    }

    return DeviceInfo(
      platform: platform,
      model: model,
      osVersion: osVersion,
      appName: packageInfo.appName,
      appVersion: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
      packageName: packageInfo.packageName,
      isPhysicalDevice: isPhysical,
    );
  }
}
