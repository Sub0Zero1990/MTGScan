import 'package:permission_handler/permission_handler.dart';

import '../application/camera_permission.dart';

/// Permesso fotocamera tramite `permission_handler`.
///
/// Richiede (WP-H) `android.permission.CAMERA` nel manifest (già presente)
/// e su iOS `NSCameraUsageDescription` + la macro
/// `PERMISSION_CAMERA=1` nel `Podfile`.
class PermissionHandlerCameraPermission implements CameraPermissionService {
  const PermissionHandlerCameraPermission();

  @override
  Future<CameraPermissionStatus> status() async =>
      _map(await Permission.camera.status);

  @override
  Future<CameraPermissionStatus> request() async =>
      _map(await Permission.camera.request());

  @override
  Future<bool> openSettings() => openAppSettings();

  static CameraPermissionStatus _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.limited => CameraPermissionStatus.granted,
    PermissionStatus.permanentlyDenied =>
      CameraPermissionStatus.permanentlyDenied,
    PermissionStatus.restricted => CameraPermissionStatus.restricted,
    PermissionStatus.denied ||
    PermissionStatus.provisional => CameraPermissionStatus.denied,
  };
}
