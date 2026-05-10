import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../../config.dart';
import '../domain/repositories/call_repository.dart';
import 'permission_service.dart';

typedef VoidCallback = void Function();
typedef IntCallback = void Function(int uid);
typedef ErrorCallback = void Function(String message);
typedef ConnectionStateChanged = void Function(
  ConnectionStateType state,
  ConnectionChangedReasonType reason,
);

class AgoraCallRepository implements CallRepository {
  AgoraCallRepository({
    required PermissionService permissionService,
    required VoidCallback onJoinSuccess,
    required IntCallback onRemoteUserJoined,
    required IntCallback onRemoteUserOffline,
    required VoidCallback onLeaveChannel,
    required ErrorCallback onError,
    required ConnectionStateChanged onConnectionStateChanged,
  })  : _permissionService = permissionService,
        _onJoinSuccess = onJoinSuccess,
        _onRemoteUserJoined = onRemoteUserJoined,
        _onRemoteUserOffline = onRemoteUserOffline,
        _onLeaveChannel = onLeaveChannel,
        _onError = onError,
        _onConnectionStateChanged = onConnectionStateChanged;

  final PermissionService _permissionService;
  final VoidCallback _onJoinSuccess;
  final IntCallback _onRemoteUserJoined;
  final IntCallback _onRemoteUserOffline;
  final VoidCallback _onLeaveChannel;
  final ErrorCallback _onError;
  final ConnectionStateChanged _onConnectionStateChanged;

  RtcEngine? _engine;
  bool _isMuted = false;

  RtcEngine? get engine => _engine;
  bool get isMuted => _isMuted;

  @override
  Future<void> initialize() async {
    await _permissionService.requestMediaPermissions();

    if (Config.agoraAppId == 'YOUR_AGORA_APP_ID') {
      throw Exception('Please set your Agora App ID in lib/config.dart');
    }

    _engine = createAgoraRtcEngine();
    await _engine!.initialize(
      const RtcEngineContext(
        appId: Config.agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    _engine!.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          _onJoinSuccess();
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          _onRemoteUserJoined(remoteUid);
        },
        onUserOffline: (
          RtcConnection connection,
          int remoteUid,
          UserOfflineReasonType reason,
        ) {
          _onRemoteUserOffline(remoteUid);
        },
        onLeaveChannel: (RtcConnection connection, RtcStats stats) {
          _onLeaveChannel();
        },
        onConnectionStateChanged: (
          RtcConnection connection,
          ConnectionStateType state,
          ConnectionChangedReasonType reason,
        ) {
          _onConnectionStateChanged(state, reason);
          if (state == ConnectionStateType.connectionStateFailed) {
            _onError('Connection failed. Please rejoin the channel.');
          }
        },
        onError: (ErrorCodeType err, String msg) {
          _onError('Agora error: ${err.name} ${msg.isEmpty ? '' : '- $msg'}');
        },
      ),
    );

    await _engine!.enableVideo();
    await _engine!.startPreview();
  }

  @override
  Future<void> join({
    required String channelName,
    required String token,
  }) async {
    final safeToken =
        (token.trim().isEmpty || token.trim() == 'YOUR_TEMP_TOKEN_OR_EMPTY')
            ? null
            : token.trim();

    await _engine?.joinChannel(
      token: safeToken,
      channelId: channelName.trim(),
      uid: 0,
      options: const ChannelMediaOptions(
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileCommunication,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
      ),
    );
  }

  @override
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _engine?.muteLocalAudioStream(_isMuted);
  }

  @override
  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  @override
  Future<void> leave() async {
    await _engine?.leaveChannel();
    await _engine?.stopPreview();
    _isMuted = false;
  }

  @override
  Future<void> dispose() async {
    await _engine?.release();
    _engine = null;
  }
}
