import 'dart:io';

import 'package:camera/camera.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = <CameraDescription>[];
  int _activeCameraIndex = 0;
  XFile? _recordedFile;

  CameraController? get controller => _controller;
  XFile? get recordedFile => _recordedFile;
  bool get hasMultipleCameras => _cameras.length > 1;

  Future<void> initialize() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw CameraException(
          'NO_CAMERA',
          'No camera was found on this device.',
        );
      }
      _activeCameraIndex = _activeCameraIndex.clamp(0, _cameras.length - 1);
      await _initializeControllerForCurrentCamera();
    } on CameraException {
      rethrow;
    } catch (error) {
      throw CameraException(
        'CAMERA_INIT_FAILED',
        'Camera initialization failed: $error',
      );
    }
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) {
      return;
    }
    _activeCameraIndex = (_activeCameraIndex + 1) % _cameras.length;
    await _initializeControllerForCurrentCamera();
  }

  Future<void> startVideoRecording() async {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      throw CameraException(
        'NOT_READY',
        'Camera is not initialized.',
      );
    }
    if (cameraController.value.isRecordingVideo) {
      throw CameraException(
        'ALREADY_RECORDING',
        'Recording is already in progress.',
      );
    }

    await cameraController.startVideoRecording();
  }

  Future<File> stopVideoRecordingAndSave() async {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      throw CameraException(
        'NOT_READY',
        'Camera is not initialized.',
      );
    }
    if (!cameraController.value.isRecordingVideo) {
      throw CameraException(
        'NOT_RECORDING',
        'There is no recording in progress.',
      );
    }

    final XFile output = await cameraController.stopVideoRecording();
    _recordedFile = output;

    final Directory tempDir = await getTemporaryDirectory();
    final String tempPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.mp4';
    final File copiedFile = await File(output.path).copy(tempPath);

    try {
      await Gal.putVideo(copiedFile.path);
    } on GalException catch (error) {
      final String message = error.toString().toLowerCase();
      if (message.contains('space') || message.contains('storage')) {
        throw const FileSystemException(
          'Storage full. Please free up space and try again.',
        );
      }
      throw FileSystemException('Failed to save video to gallery: $error');
    }

    return copiedFile;
  }

  Future<void> _initializeControllerForCurrentCamera() async {
    await _controller?.dispose();
    _controller = CameraController(
      _cameras[_activeCameraIndex],
      ResolutionPreset.high,
      enableAudio: true,
    );
    await _controller!.initialize();
  }

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }
}
