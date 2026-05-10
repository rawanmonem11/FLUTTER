import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../config.dart';
import '../providers/call_provider.dart';
import 'call_screen.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final TextEditingController _channelController = TextEditingController();

  @override
  void dispose() {
    _channelController.dispose();
    super.dispose();
  }

  Future<void> _handleJoin() async {
    FocusScope.of(context).unfocus();
    final callProvider = context.read<CallProvider>();
    final joined =
        await callProvider.join(_channelController.text, Config.agoraToken);
    if (!mounted || !joined) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CallScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CallProvider>(
      builder: (BuildContext context, CallProvider provider, _) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.video_call_rounded,
                        size: 78, color: Color(0xFF4C8DFF)),
                    const SizedBox(height: 20),
                    const Text(
                      'Start a 1-on-1 Call',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _channelController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Channel Name',
                        hintText: 'e.g. meeting_room_1',
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (provider.error != null) ...<Widget>[
                      Text(
                        provider.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: provider.isJoining ? null : _handleJoin,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF4C8DFF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: provider.isJoining
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Join'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
