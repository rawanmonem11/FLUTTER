import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/call_provider.dart';
import '../widgets/call_controls.dart';

class CallScreen extends StatelessWidget {
  const CallScreen({super.key});

  Future<void> _endCall(BuildContext context) async {
    await context.read<CallProvider>().leave();
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (BuildContext context, CallProvider provider, _) {
        final engine = provider.engine;
        return Scaffold(
          body: Stack(
            children: <Widget>[
              Positioned.fill(
                child: _RemoteVideoView(
                  engine: engine,
                  remoteUid: provider.remoteUid,
                  activeChannel: provider.activeChannel,
                ),
              ),
              Positioned(
                top: 52,
                right: 16,
                child: _LocalPipView(engine: engine),
              ),
              if (provider.isReconnecting)
                const Positioned(
                  top: 18,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _StatusBadge(text: 'Reconnecting...'),
                  ),
                ),
              if (provider.error != null)
                Positioned(
                  top: provider.isReconnecting ? 56 : 18,
                  left: 0,
                  right: 0,
                  child: Center(child: _StatusBadge(text: provider.error!)),
                ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: CallControls(
                  isMuted: provider.isMuted,
                  onToggleMute: provider.toggleMute,
                  onSwitchCamera: provider.switchCamera,
                  onEndCall: () => _endCall(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RemoteVideoView extends StatelessWidget {
  const _RemoteVideoView({
    required this.engine,
    required this.remoteUid,
    required this.activeChannel,
  });

  final RtcEngine? engine;
  final int? remoteUid;
  final String? activeChannel;

  @override
  Widget build(BuildContext context) {
    if (engine == null || remoteUid == null || activeChannel == null) {
      return Container(
        color: const Color(0xFF0B0D12),
        child: const Center(
          child: Text(
            'Waiting for remote user...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      );
    }

    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: engine!,
        canvas: VideoCanvas(uid: remoteUid),
        connection: RtcConnection(channelId: activeChannel!),
      ),
    );
  }
}

class _LocalPipView extends StatelessWidget {
  const _LocalPipView({required this.engine});

  final RtcEngine? engine;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      clipBehavior: Clip.antiAlias,
      child: engine == null
          ? const Center(child: CircularProgressIndicator())
          : AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: engine!,
                canvas: const VideoCanvas(uid: 0),
              ),
            ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
