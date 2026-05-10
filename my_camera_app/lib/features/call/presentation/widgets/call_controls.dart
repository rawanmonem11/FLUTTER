import 'package:flutter/material.dart';

class CallControls extends StatelessWidget {
  const CallControls({
    super.key,
    required this.isMuted,
    required this.onToggleMute,
    required this.onSwitchCamera,
    required this.onEndCall,
  });

  final bool isMuted;
  final VoidCallback onToggleMute;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEndCall;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            _ControlButton(
              icon: isMuted ? Icons.mic_off : Icons.mic,
              color: isMuted ? Colors.orange : const Color(0xFF1F2635),
              onTap: onToggleMute,
            ),
            _ControlButton(
              icon: Icons.cameraswitch_outlined,
              color: const Color(0xFF1F2635),
              onTap: onSwitchCamera,
            ),
            _ControlButton(
              icon: Icons.call_end,
              color: const Color(0xFFE53935),
              onTap: onEndCall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Icon(icon, size: 26, color: Colors.white),
        ),
      ),
    );
  }
}
