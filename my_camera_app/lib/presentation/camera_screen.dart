import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:my_camera_app/presentation/camera_notifier.dart';
import 'package:my_camera_app/presentation/video_playback_screen.dart';
import 'package:provider/provider.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CameraNotifier>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraNotifier>(
      builder: (BuildContext context, CameraNotifier notifier, _) {
        final CameraController? controller = notifier.controller;
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: <Widget>[
              Positioned.fill(
                child: _buildPreview(notifier, controller),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: notifier.hasMultipleCameras && !notifier.isLoading
                        ? notifier.switchCamera
                        : null,
                    icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _buildRecordingIndicator(notifier),
                ),
              ),
              if (notifier.errorMessage != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: SafeArea(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        notifier.errorMessage!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _buildThumbnail(context, notifier.lastRecordedVideo),
                        _buildRecordButton(notifier),
                        const SizedBox(width: 64),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreview(CameraNotifier notifier, CameraController? controller) {
    if (notifier.isLoading && (controller == null || !controller.value.isInitialized)) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (!notifier.hasPermissions) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Permissions are required to use camera recording.',
            style: TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: Text(
          'Camera initialization failed.',
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    return CameraPreview(controller);
  }

  Widget _buildRecordingIndicator(CameraNotifier notifier) {
    if (!notifier.isRecording) {
      return const SizedBox.shrink();
    }
    final Duration duration = notifier.recordingDuration;
    final String clock = [
      duration.inMinutes.remainder(60).toString().padLeft(2, '0'),
      duration.inSeconds.remainder(60).toString().padLeft(2, '0'),
    ].join(':');
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            clock,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordButton(CameraNotifier notifier) {
    final bool busy = notifier.isLoading;
    return GestureDetector(
      onTap: busy
          ? null
          : notifier.isRecording
              ? notifier.stopRecording
              : notifier.startRecording,
      child: Container(
        width: 82,
        height: 82,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: notifier.isRecording ? Colors.red : Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context, File? file) {
    if (file == null || !file.existsSync()) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.video_file, color: Colors.white70),
      );
    }
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VideoPlaybackScreen(videoPath: file.path),
          ),
        );
      },
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: const Icon(Icons.play_arrow, color: Colors.white),
      ),
    );
  }
}
