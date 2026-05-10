abstract class CallRepository {
  Future<void> initialize();

  Future<void> join({
    required String channelName,
    required String token,
  });

  Future<void> toggleMute();

  Future<void> switchCamera();

  Future<void> leave();

  Future<void> dispose();
}
