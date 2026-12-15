import 'package:equatable/equatable.dart';

import 'device_platform.dart';

/// Platform-agnostic snapshot of device & application metadata.
class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.platform,
    required this.model,
    required this.osVersion,
    required this.appName,
    required this.appVersion,
    required this.buildNumber,
    required this.packageName,
    this.isPhysicalDevice = true,
  });

  final DevicePlatform platform;
  final String model;
  final String osVersion;
  final String appName;
  final String appVersion;
  final String buildNumber;
  final String packageName;
  final bool isPhysicalDevice;

  @override
  List<Object?> get props => [
        platform,
        model,
        osVersion,
        appName,
        appVersion,
        buildNumber,
        packageName,
        isPhysicalDevice,
      ];
}
