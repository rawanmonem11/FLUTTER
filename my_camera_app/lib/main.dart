import 'package:flutter/material.dart';
import 'package:my_camera_app/presentation/camera_notifier.dart';
import 'package:my_camera_app/presentation/camera_screen.dart';
import 'package:my_camera_app/services/camera_service.dart';
import 'package:my_camera_app/services/permission_service.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const CameraApp());
}

class CameraApp extends StatelessWidget {
  const CameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<CameraNotifier>>[
        ChangeNotifierProvider<CameraNotifier>(
          create: (_) => CameraNotifier(
            cameraService: CameraService(),
            permissionService: PermissionService(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Camera Recorder',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
          scaffoldBackgroundColor: Colors.black,
          useMaterial3: true,
        ),
        home: const CameraScreen(),
      ),
    );
  }
}
