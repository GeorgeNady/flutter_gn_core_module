import 'package:equatable/equatable.dart';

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
