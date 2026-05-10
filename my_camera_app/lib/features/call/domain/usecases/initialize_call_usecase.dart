import '../repositories/call_repository.dart';

class InitializeCallUseCase {
  InitializeCallUseCase(this._repository);

  final CallRepository _repository;

  Future<void> call() => _repository.initialize();
}
