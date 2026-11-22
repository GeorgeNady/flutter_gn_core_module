import 'dart:typed_data';

/// Router-agnostic navigation contract (can be backed by GoRouter, AutoRoute, or Navigator 2.0).
abstract interface class CoreNavigator {
  Future<void> push(String route, {Object? extra});

  Future<void> replace(String route, {Object? extra});

  Future<void> go(String route, {Object? extra});

  void pop<T>([T? result]);

  bool canPop();
}

/// Navigation contract that awaits a typed result [R] from a target flow.
abstract interface class ResultNavigator {
  Future<R?> pushForResult<R>(String route, {Object? extra});
}

/// Normalized runtime permission categories (plugin-agnostic).
enum CorePermission {
  camera,
  photos,
  storage,
  location,
  contacts,
  notifications,
  microphone,
}

enum CorePermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

/// Plugin-agnostic permission request contract.
abstract interface class PermissionManager {
  Future<CorePermissionStatus> check(CorePermission permission);

  Future<CorePermissionStatus> request(CorePermission permission);

  Future<bool> openAppSettings();
}

/// Plugin-agnostic file operations contract.
abstract interface class FileManager {
  Future<String> saveBytes({
    required String fileName,
    required Uint8List bytes,
  });

  Future<Uint8List?> readBytes(String path);

  Future<bool> deleteFile(String path);
}

/// Plugin-agnostic native share sheet contract.
abstract interface class ShareSheetManager {
  Future<void> shareText(String text, {String? subject});

  Future<void> shareFile(String filePath, {String? text, String? mimeType});
}
