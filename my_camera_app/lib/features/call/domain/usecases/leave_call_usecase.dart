import '../repositories/call_repository.dart';

class LeaveCallUseCase {
  LeaveCallUseCase(this._repository);

  final CallRepository _repository;

  Future<void> call() => _repository.leave();
}
