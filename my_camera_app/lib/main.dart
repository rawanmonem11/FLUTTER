import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/call/presentation/providers/call_provider.dart';
import 'features/call/presentation/screens/join_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VideoCallApp());
}

class VideoCallApp extends StatelessWidget {
  const VideoCallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CallProvider>(
      create: (_) => CallProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '1-on-1 Video Call',
        theme: AppTheme.darkTheme,
        home: const JoinScreen(),
      ),
    );
  }
}
