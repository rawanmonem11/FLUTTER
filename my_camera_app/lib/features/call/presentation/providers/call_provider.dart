import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';

import '../../data/agora_call_repository.dart';
import '../../data/permission_service.dart';
import '../../domain/usecases/initialize_call_usecase.dart';
import '../../domain/usecases/join_call_usecase.dart';
import '../../domain/usecases/leave_call_usecase.dart';

class CallProvider extends ChangeNotifier {
  CallProvider() {
    _repository = AgoraCallRepository(
      permissionService: PermissionService(),
      onJoinSuccess: _handleJoinSuccess,
      onRemoteUserJoined: _handleUserJoined,
      onRemoteUserOffline: _handleUserOffline,
      onLeaveChannel: _handleLeaveChannel,
      onError: _setError,
      onConnectionStateChanged: _onConnectionStateChanged,
    );
    _initializeUseCase = InitializeCallUseCase(_repository);
    _joinUseCase = JoinCallUseCase(_repository);
    _leaveUseCase = LeaveCallUseCase(_repository);
  }

  late final AgoraCallRepository _repository;
  late final InitializeCallUseCase _initializeUseCase;
  late final JoinCallUseCase _joinUseCase;
  late final LeaveCallUseCase _leaveUseCase;

  bool _isInitializing = false;
  bool _isJoining = false;
  bool _isInCall = false;
  bool _isReconnecting = false;
  int? _remoteUid;
  String? _activeChannel;
  String? _error;

  bool get isInitializing => _isInitializing;
  bool get isJoining => _isJoining;
  bool get isInCall => _isInCall;
  bool get isReconnecting => _isReconnecting;
  int? get remoteUid => _remoteUid;
  String? get activeChannel => _activeChannel;
  String? get error => _error;
  bool get isMuted => _repository.isMuted;
  RtcEngine? get engine => _repository.engine;

  Future<bool> initialize() async {
    if (_isInitializing || engine != null) return true;
    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      await _initializeUseCase();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> join(String channelName, String token) async {
    if (channelName.trim().isEmpty) {
      _setError('Channel name cannot be empty.');
      return false;
    }

    _isJoining = true;
    _error = null;
    notifyListeners();

    try {
      final ready = await initialize();
      if (!ready) return false;
      await _joinUseCase(channelName: channelName, token: token);
      _activeChannel = channelName.trim();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _isJoining = false;
      notifyListeners();
    }
  }

  Future<void> leave() async {
    try {
      await _leaveUseCase();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> toggleMute() async {
    try {
      await _repository.toggleMute();
      notifyListeners();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> switchCamera() async {
    try {
      await _repository.switchCamera();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _handleJoinSuccess() {
    _isInCall = true;
    _isReconnecting = false;
    _error = null;
    notifyListeners();
  }

  void _handleUserJoined(int uid) {
    _remoteUid = uid;
    notifyListeners();
  }

  void _handleUserOffline(int uid) {
    if (_remoteUid == uid) {
      _remoteUid = null;
      notifyListeners();
    }
  }

  void _handleLeaveChannel() {
    _isInCall = false;
    _isReconnecting = false;
    _remoteUid = null;
    _activeChannel = null;
    notifyListeners();
  }

  void _onConnectionStateChanged(
    ConnectionStateType state,
    ConnectionChangedReasonType reason,
  ) {
    _isReconnecting =
        state == ConnectionStateType.connectionStateReconnecting ||
            state == ConnectionStateType.connectionStateConnecting;

    if (state == ConnectionStateType.connectionStateDisconnected &&
        _isInCall &&
        reason == ConnectionChangedReasonType.connectionChangedInterrupted) {
      _setError('Connection dropped. Trying to reconnect...');
    }
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
