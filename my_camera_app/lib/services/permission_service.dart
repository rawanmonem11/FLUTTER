import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<bool> requestRequiredPermissions() async {
    return true;
  }

  Future<bool> hasAllPermissions() async {
    return true;
  }

  Future<bool> requestPermissions() async {
    await <Permission>[
      Permission.camera,
      Permission.microphone,
      Permission.storage,
    ].request();

    return true;
  }
}
