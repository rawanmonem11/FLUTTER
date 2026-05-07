import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:my_camera_app/services/camera_service.dart';
import 'package:my_camera_app/services/permission_service.dart';

class CameraNotifier extends ChangeNotifier {
  CameraNotifier({
    required CameraService cameraService,
    required PermissionService permissionService,
  })  : _cameraService = cameraService,
        _permissionService = permissionService;

  final CameraService _cameraService;
  final PermissionService _permissionService;

  bool _isLoading = false;
  bool _hasPermissions = false;
  bool _isRecording = false;
  String? _errorMessage;
  Duration _recordingDuration = Duration.zero;
  Timer? _timer;
  File? _lastRecordedVideo;

  bool get isLoading => _isLoading;
  bool get hasPermissions => _hasPermissions;
  bool get isRecording => _isRecording;
  String? get errorMessage => _errorMessage;
  Duration get recordingDuration => _recordingDuration;
  File? get lastRecordedVideo => _lastRecordedVideo;
  CameraController? get controller => _cameraService.controller;
  bool get hasMultipleCameras => _cameraService.hasMultipleCameras;

  Future<void> initialize() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _hasPermissions = await _permissionService.requestRequiredPermissions();
      if (!_hasPermissions) {
        _errorMessage = 'Camera, microphone, and storage permissions are required.';
        return;
      }
      await _cameraService.initialize();
    } on CameraException catch (error) {
      _errorMessage = error.description ?? 'Camera initialization failed.';
    } catch (error) {
      _errorMessage = 'Camera initialization failed: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> switchCamera() async {
    if (_isLoading) return;
    _setLoading(true);
    _errorMessage = null;
    try {
      await _cameraService.switchCamera();
    } on CameraException catch (error) {
      _errorMessage = error.description ?? 'Could not switch camera.';
    } catch (error) {
      _errorMessage = 'Could not switch camera: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> startRecording() async {
    if (_isLoading || _isRecording) return;
    _errorMessage = null;
    try {
      await _cameraService.startVideoRecording();
      _isRecording = true;
      _recordingDuration = Duration.zero;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _recordingDuration += const Duration(seconds: 1);
        notifyListeners();
      });
      notifyListeners();
    } on CameraException catch (error) {
      _errorMessage = error.description ?? 'Failed to start recording.';
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Failed to start recording: $error';
      notifyListeners();
    }
  }

  Future<void> stopRecording() async {
    if (_isLoading || !_isRecording) return;
    _setLoading(true);
    _errorMessage = null;
    try {
      final File savedVideo = await _cameraService.stopVideoRecordingAndSave();
      _lastRecordedVideo = savedVideo;
      _isRecording = false;
      _recordingDuration = Duration.zero;
      _timer?.cancel();
    } on FileSystemException {
      _errorMessage = 'Storage full. Free some space and try recording again.';
    } on CameraException catch (error) {
      _errorMessage = error.description ?? 'Failed to stop recording.';
    } catch (error) {
      _errorMessage = 'Failed to save recording: $error';
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraService.dispose();
    super.dispose();
  }
}
