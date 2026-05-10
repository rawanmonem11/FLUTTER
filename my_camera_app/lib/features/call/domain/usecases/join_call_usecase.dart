import '../repositories/call_repository.dart';

class JoinCallUseCase {
  JoinCallUseCase(this._repository);

  final CallRepository _repository;

  Future<void> call({
    required String channelName,
    required String token,
  }) {
    return _repository.join(channelName: channelName, token: token);
  }
}
