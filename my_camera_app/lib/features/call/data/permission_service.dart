import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  Future<void> requestMediaPermissions() async {
    final statuses = await <Permission>[
      Permission.camera,
      Permission.microphone,
    ].request();

    final cameraGranted = statuses[Permission.camera]?.isGranted ?? false;
    final micGranted = statuses[Permission.microphone]?.isGranted ?? false;

    if (!cameraGranted || !micGranted) {
      throw Exception('Camera and microphone permissions are required.');
    }
  }
}
